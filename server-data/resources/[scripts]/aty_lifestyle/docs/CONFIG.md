# aty_lifestyle - Configuration reference

Every config file of the resource: what it controls, the important keys with their shipped defaults and units, and a set of recipes at the end. Defaults here are read from the files in this folder; if a value in your copy differs, your file wins. For installation see [INSTALL.md](INSTALL.md), for the feature overview see [aty_lifestyle.md](aty_lifestyle.md).

## How the config works

- `config.lua` and `config/*.lua` are shared scripts (loaded on client and server, in the order of `fxmanifest.lua`). Do not put secrets in them: clients can read them. Server-only settings live in `server/config.lua`.
- A later file can use tables defined by an earlier one: `config/tablegames*.lua` add to `Config.Games`, which `config/games.lua` creates, so keep the manifest order if you add a file.
- Config is read when the resource starts. After an edit run `restart aty_lifestyle`. Stations, venue prices set by a boss, routes recorded in game and every player profile live in the database, not in the config (see "What is stored in the database").
- Units: times named `...Ms` are milliseconds, `...Seconds` / `...Minutes` / `...Hours` / `...Days` are what they say, distances are metres, speeds are metres per second, shares and chances are 0 to 1 (0.05 = 5 %), money is whole dollars of the account named by the key.
- Change values, do not delete whole tables: the code reads them directly.
- `Config.Modules[name] ~= false` is the on switch: a module you leave out stays on.

### Files at a glance

| File | Controls |
|---|---|
| `config.lua` | Global switches: language, currency, money accounts, modules, UI, commands, keys, app item, admin permission, interaction distances, rate limits |
| `config/progress.lua` | Body stats and hobby skills, tiers, gain curve, daily caps, decay, energy, soreness, strain, in-game effects, needs, buffs |
| `config/stations.lua` | Station types (models, radius, what they offer), placement categories, snap models, placement mode steps |
| `config/exercises.lua` | Every gym exercise: minigame checks, gains, energy, soreness, animations, props, poses |
| `config/venues.lua` | Venues and the starter station layout, owned business venues (passes, shop), exam venue |
| `config/routes.lua` | Route kinds, route rules, Run Club, starter routes |
| `config/games.lua` | Stakes and betting, arm wrestling, streetball, boxing, tennis, table tennis, beach volleyball and their NPC levels |
| `config/tablegames.lua` | Table scene (camera, models, seating, bots, board and card layout), Last Card, LS Tycoon |
| `config/tablegames_chess.lua`, `_checkers`, `_batak`, `_pisti`, `_blackjack` | Rules, timers and bot strength of each table game |
| `config/hobbies.lua` | Busking (songs, tips, NPC tips) and painting (canvas, gallery prices, limits) |
| `config/social.lua` | Coaching certificates and classes, tournaments, weekly rewards |
| `config/records.lua` | Leaderboard metrics and which ones get weekly rewards |
| `config/achievements.lua` | Achievement list and conditions |
| `config/items.lua` | Usable item effects and the item names used by other systems |
| `server/config.lua` | Discord webhooks and their thresholds (server only) |
| `server/open.lua` | Lua hooks for your other scripts (drunk level, app block, strain, medic job, extra activity check) |
| `locales/*.json`, `locales/ui/*.json` | Texts. `Config.Language` picks the language, missing keys fall back to English |

## config.lua

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.Debug` | boolean | `false` | Fit / seat debug reports to the server console (seated exercises, camera restores, bone fit) |
| `Config.Language` | string | `'en'` | `'en'` or `'tr'` (`locales/<lang>.json`, `locales/ui/*.<lang>.json`) |
| `Config.Currency` | table | `{ symbol = '$', locale = 'en-US', position = 'before' }` | How money is shown in the app |
| `Config.MoneyAccount` | string | `'cash'` | Account charged for wagers, bets, tips, passes, shop and class fees (`'cash'` or `'bank'`) |
| `Config.PayoutAccount` | string | `'bank'` | Account that receives tournament prizes, weekly money and gallery sales |
| `Config.Modules` | table | all `true` | `fitness`, `routes`, `armwrestle`, `streetball`, `boxing`, `tennis`, `pingpong`, `volleyball`, `lastcard`, `tycoon`, `chess`, `checkers`, `batak`, `pisti`, `blackjack`, `betting`, `wagers`, `busking`, `painting`, `coaching`, `tournaments`, `venues`. A disabled module's stations are not spawned and its game / feature is refused. `wagers = false` caps stakes at 0 (friendly matches only) |
| `Config.UI` | table | `accent = '#69ffec'`, `reducedMotion = false`, `sounds = false` | NUI accent colour, reduced motion, UI and game sound effects (busking music is separate) |
| `Config.Commands` | table | `app = 'lifestyle'`, `admin = 'lsadmin'`, `pushups`, `situps`, `warmup`, `meditate`, `flex`, `cancel = 'lscancel'` | Command names without the slash. Defaults: `pushups = 'pushups'`, `situps = 'situps'`, `warmup = 'warmup'`, `meditate = 'meditate'`, `flex = 'flex'`. A missing `warmup`, `meditate` or `flex` entry registers no command |
| `Config.Keys` | table | `app = ''`, `accept = 'Y'`, `decline = 'N'` | Default keys. Players rebind them in the FiveM key settings. Empty = no default key |
| `Config.AppItem` | string / nil | `'fitness_watch'` | Item that opens the app (nil = command / key only) |
| `Config.Admin` | table | `levels = { 'god', 'admin' }`, `ace = 'aty_lifestyle.admin'` | Framework permission levels / groups, then the ACE fallback. See INSTALL.md section 4 |
| `Config.Interaction` | table | `distance = 2.0`, `streamDistance = 70.0`, `playerMenuDistance = 3.0`, `targetHeight = 0.25`, `blips = true` | Target distance added to a station's radius, radius in which station props spawn, player menu distance, height of the target circle above the station floor (a type can set `targetZ`), venue blips |
| `Config.Security.rate` | table | see below | Rate limit per request class as `{ max requests, window in ms }` |
| `Config.Security.logSuspicious` | boolean | `true` | Log suspicious requests (also to the ledger) |
| `Config.Security.serverSlack` | number (m) | `2.5` | Extra metres allowed between a player and a station in the server's distance check |
| `Config.LedgerRetentionDays` | number (days) | `60` | Ledger rows older than this are pruned |

`Config.Security.rate` defaults: `session {12, 10000}`, `report {80, 10000}`, `match {12, 10000}`, `bet {8, 10000}`, `tip {6, 10000}`, `app {40, 10000}`, `admin {80, 10000}`, `tablegame {40, 10000}`, `art {6, 60000}`, `social {10, 10000}`, `debug {60, 10000}`, `rally {40, 10000}` (tennis / table tennis / volleyball hits and serves). A class that is not listed is not limited. `report` covers minigame session reports, route checkpoints, busking free-play notes and streetball reports, `rally` the hits and serves of the rally games, so do not set them too low.

## config/progress.lua

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.Stats` | table | strength 15, stamina 15, lung 15, mind 20 | Body stats, 0 to 100. `start` is a new character's value, `gta` the GTA stat the client writes (`MP0_STRENGTH`, `MP0_STAMINA`, `MP0_LUNG_CAPACITY`; mind has none) |
| `Config.StatOrder` | list | strength, stamina, lung, mind | Display order |
| `Config.Skills` | table | basketball, boxing, music, art (start 0) | Hobby skills, 0 to 100 |
| `Config.SkillOrder` | list | basketball, boxing, music, art | Display order |
| `Config.Tiers` | list | `{ 0, 20, 40, 60, 80 }` | Tier thresholds (Rookie, Amateur, Semi-pro, Pro, Legend) |
| `Config.Progress.max` | number | `100` | Stat cap |
| `Config.Progress.curve` | number | `112` | Gain is multiplied by `1 - value / curve`: the higher the stat, the slower it grows |
| `Config.Progress.dailyCap` | table | `4.0` per stat | Most a stat can grow per real day (server date) |
| `Config.Progress.skillDailyCap` | number | `6.0` | Same for a skill |
| `Config.Progress.decay` | table | `enabled = true`, `graceHours = 48`, `perDay = 1.0`, `floorShare = 0.5` | No loss while you trained within `graceHours`; then `perDay` points per day; never below `floorShare` of the peak |
| `Config.Progress.energy` | table | `max = 100`, `regenPerMinute = 0.35`, `exhaustedBelow = 15`, `exhaustedMult = 0.5` | Energy pool (about 4.8 h from empty to full). Below `exhaustedBelow` gains are multiplied by `exhaustedMult` and strain risk rises |
| `Config.Progress.soreness` | table | `decayPerMinute = 0.8`, `walkAbove = 65`, `walkMinutes = 6` | Soreness decay; above `walkAbove` after a session the sore walk style plays for `walkMinutes` |
| `Config.Progress.strain` | table | `enabled = true`, `chance = 0.10`, `sorenessAbove = 80`, `minutes = 20`, `blocksTraining = true` | Chance of a muscle strain per heavy set while exhausted or very sore; heals alone after `minutes`; a muscle balm or a medic cures it at once |
| `Config.Progress.sweat.minutes` | number | `12` | Sweat duration |
| `Config.Effects` | table | `gtaStats = true`, `melee { enabled, maxBonus = 0.20 }`, `underwater { enabled, min = 10, max = 45 }`, `maxStamina { enabled = false, min = 100, max = 125 }`, `sprint { enabled = false, max = 1.08 }`, `stressRelief { enabled, everyMinutes = 10, maxPoints = 4 }`, `steadiness.maxBonus = 0.35` | What the stats do in the game. `sprint` is off because anticheats may flag it |
| `Config.Needs` | table | `train`, `yoga`, `route`, `match`, `shower`, `warmup`, `meditate` | Hunger / thirst / stress delta added per finished set or match, on the framework's 0 to 100 scale through aty_lib (a negative number lowers the value). For example `train = { hunger = -2, thirst = -4, stress = -2 }`, `meditate = { stress = -12 }` |
| `Config.Buffs` | table | `protein` 20 min x1.3 strength; `fresh` 10 min x1.1 mind; `warm` 15 min x1.05 strength + stamina (`strainMult = 0.35`); `focus` 15 min x1.15 mind + lung | Temporary buffs: `minutes`, `mult`, `stats` |

## config/stations.lua

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.StationTypes` | table | 30 types | One entry per type. Keys: `label` (text key `st_<id>` in `locales/ui/common.*.json`), `icon`, `category` (`fitness`, `games`, `hobbies`, `venue`), `module` (a `Config.Modules` name, nil = always on), `model` (prop, nil = none), `radius` (m), and one of `exercises` (list of exercise ids), `game` (a `Config.Games` id) or `action`. Optional: `propZ`, `targetZ` (height offsets), `tableSeats` (chairs around the prop) |
| `Config.StationCategories` | list | `fitness`, `games`, `hobbies`, `venue` | Order of the "place new" grid in the admin panel |
| `Config.SnapModels` | table | per type | Map props a station can snap onto in placement mode (F) and with `/lssnap` |
| `Config.Placement` | table | `maxDistance = 30.0`, `snapRadius = 2.5`, `rotateStep = 15.0`, `fineRotateStep = 1.0`, `nudgeStep = 0.05`, `fineNudgeStep = 0.01`, `heightStep = 0.05` | Placement mode: how far the ghost follows your aim, snap radius, rotation (degrees), nudge and height steps (metres) |

Station types shipped:

| Category | Types |
|---|---|
| fitness | `bench`, `curls`, `squat`, `tower`, `chinup`, `treadmill`, `exbike`, `recumbent`, `bag`, `yoga`, `shower` (action `shower`) |
| games | `armwrestle`, `hoop`, `tennis`, `volleyball`, `pingpong`, `cardtable`, `chesstable`, `checkerstable`, `bataktable`, `pistitable`, `blackjacktable`, `boardtable`, `ring` |
| hobbies | `busk` (action `busk`), `easel` (action `paint`), `gallery` (action `gallery`) |
| venue | `reception` (action `venue`), `route` (action `route`), `hof` (action `hof`, no module) |

Types with `model = nil` spawn no prop of their own (`shower`, `hoop`, `tennis`, `volleyball`, `ring`, `busk`, `gallery`, `reception`, `hof`; a `hoop` snaps onto the map's basketball net; its `propYaw = 180` turns the hoop prop so the station heading, the placement arrow, points into the court). `tennis` and `volleyball` are placed on the centre of the net, heading along the court. The seven table types (`cardtable`, `chesstable`, `checkerstable`, `bataktable`, `pistitable`, `blackjacktable`, `boardtable`) use `prop_chateau_table_01` (a round wooden table, 1.32 m, turned 45 deg by `propYaw` so its legs sit between the seats) and spawn bistro chairs around it (`tableSeats`). Use roadside props for tables: interior props (`v_res_*`, `v_ilev_*`) only exist near the interiors that load them. `bag` has `propZ = -0.5`.

## config/exercises.lua

`Config.Exercises` has 16 exercises. A set is a list of `checks` (minigames the server plans and scores): `timing` (a marker sweeps a bar, press E in the zone), `sequence` (arrow keys), `hold` (fill a bar and release in the zone), `rhythm` (notes on lanes). Shorthand `{ 'timing', 10 }` = 10 timing checks.

| Key per exercise | Meaning |
|---|---|
| `checks`, `params` | Minigame list and its tuning. `timing`: `zone` (width of the green zone as a share of the bar), `perfect` (share of the zone), `period` (ms per sweep), `windowMs` (time to press). `sequence`: `keys`, `windowMs`, `perfectShare`. `hold`: `fillMs`, `zone`, `perfect`, `windowMs`. `rhythm`: `lanes`, `beats`, `periodMs` (ms between notes), `hitMs`, `perfectMs`, `pattern` |
| `gains` / `skills` | Stat / skill points of a full set before curve, caps and buffs |
| `energy` / `soreness` | Energy cost and soreness added by a full set (negative soreness heals) |
| `heavy` | A heavy set can strain a muscle |
| `needs` / `buff` | Key of `Config.Needs` and buff granted |
| `anywhere` | Needs no station (command or item) |
| `needsMat`, `matBonus` | Needs a yoga mat item or a yoga station within 2.5 m; gain multiplier with a mat (`1.15` for push-ups and sit-ups) |
| `weights` (bench) | Plate list: `kg`, `mult` (gain), `zone` (zone scale), `min` (Strength needed) |
| `spotter` (bench) | `saves`, `gainMult`, `spotterGains` |
| `anim`, `props`, `pose`, `poseByModel`, `seat`, `seatOffset`, `camera`, `repSync` ... | Animations and fit. Poses are in station space; calibrate with `/lspose` instead of editing by hand |

| Exercise | Checks | Gains | Energy | Soreness | Notes |
|---|---|---|---|---|---|
| `bench` | timing x10 | strength 0.95, stamina 0.15 | 9 | 14 | heavy; plates 40-140 kg; spotter |
| `curls` | timing x10 | strength 0.65, stamina 0.1 | 6 | 8 | |
| `chinups` | rhythm, 14 beats | strength 0.7, stamina 0.35 | 8 | 12 | heavy |
| `dips` | rhythm, 14 beats | strength 0.75, stamina 0.25 | 7 | 11 | heavy; custom clip |
| `squats` | timing x8 | strength 0.75, stamina 0.2 | 8 | 12 | heavy; custom clip |
| `pushups` | rhythm, 16 beats | stamina 0.5, strength 0.4 | 6 | 7 | anywhere; mat bonus |
| `situps` | rhythm, 16 beats | stamina 0.55, strength 0.3 | 6 | 6 | anywhere; mat bonus |
| `treadmill` | rhythm, 24 beats | stamina 0.8, lung 0.45 | 7 | 4 | |
| `bike` | rhythm, 24 beats | stamina 0.75, lung 0.35 | 7 | 4 | custom clip |
| `bike_recumbent` | rhythm, 24 beats | stamina 0.7, lung 0.3, strength 0.1 | 6 | 4 | custom clip |
| `bag` | sequence x6 | strength 0.5, stamina 0.5; boxing skill 0.8 | 8 | 9 | |
| `warmup` | rhythm, 12 beats | stamina 0.15 | 2 | -6 | anywhere; `warm` buff; custom clip `warmup2` |
| `meditate` | 4 holds | mind 0.6 | 0 | -4 | anywhere; `focus` buff |
| `flex` | timing x5 | mind 0.15, strength 0.05 | 2 | 0 | anywhere |
| `yoga` | 5 checks (hold / sequence) | mind 0.85, lung 0.45 | 4 | -10 | anywhere; needs mat |
| `yoga_flow` | 7 checks (hold / sequence) | mind 1.0, lung 0.5, stamina 0.1 | 5 | -14 | anywhere; needs mat; ten poses |

Also in this file: `Config.TiredAnim = { 'rcmfanatic1out_of_breath', 'p_zero_tired_01', 3200 }` (clip played after a heavy or long set, duration ms) and `Config.Shower` (`seconds = 9`, male and female clips).

## config/venues.lua

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.SeedStations` | boolean | `true` | Copy the `stations` of every venue into the database once (first start, or after `lifestyle_reseed`) |
| `Config.Venues` | table | `muscle_beach`, `boardwalk`, `legion`, `pier`, `iron_gym` | See below |
| `Config.ExamVenue` | string | `'muscle_beach'` | Where certificate exams are taken when no owned venue offers them |

A venue entry: `label`, `coords` (vector3), `radius` (m), `blip = { sprite, colour, scale }` (optional), `public`, `stations`.

- `stations`: list of `{ type = '<station type>', coords = vector4(x, y, z, heading), data = { ... } }`. `data` may hold `spawnProp = false` (the map already has the prop), `model` (the map prop the station sits on), `radius` (m, overrides the type's), `route` (route id for a `route` station), `rim` (hoop rim position), `poses` (calibrated exercise poses). Seed entries with an unknown `type` are skipped.
- A business venue has `public = false` and `owner = { job, bossGrade, society }`, plus `passes = { day = <price>, week = <price> }`, `shop = { <item> = <price> }`, `classes = true`, `exams = true` (classes are always allowed in public venues; exams are taken at `Config.ExamVenue` or at a venue with `exams = true`). Staff of `owner.job` use it free, the boss (grade at least `bossGrade`) sets prices in the app, non-members are refused at its stations until they buy a pass. Prices saved by a boss override the config default.
- Shipped venues: Muscle Beach (17 stations), Vespucci Boardwalk (4), Legion Square (1), Del Perro Pier (2) and the empty owned `iron_gym`: 24 seeded stations in total.

## config/routes.lua

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.RouteKinds` | table | `jog`, `swim`, `bike` | Per kind: `label` (text key), `icon`, `maxSpeed` (m/s, split-speed check), `onFoot` / `swim` / `bicycle` (what the runner must be doing), `gains` (stats per km), `perKm` (gain scale), `needs` (key of `Config.Needs`), `energyPerKm`. Defaults: jog 9.5 m/s, swim 4.0, bike 22.0 |
| `Config.RouteRules` | table | `radius = 8.0`, `heightTolerance = 8.0`, `timeoutSeconds = 900`, `runClub { maxMembers = 8, joinRadius = 20.0, gatherSeconds = 30, countdown = 5 }`, `minGainKm = 0.25` | Checkpoint reach (x / y; the server accepts 1.6 x this because it sees the runner a moment late), height tolerance, run timeout, group runs, shortest route that still gives stat gains (shorter ones still count for times) |
| `Config.Routes` | table | `vespucci_jog` | Routes defined in config: `label`, `kind`, `checkpoints` (list of vector3, at least 2). Loaded at every start (shown as source `config`); routes recorded in game are stored in the database |

## config/games.lua

### Stakes, betting, spectators

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.Wagers` | table | `min = 0`, `max = 25000`, `houseCut = 0.05`, `inviteSeconds = 25`, `challengeRadius = 30.0` | Stakes between players. `min = 0` allows friendly matches. `houseCut` is the share of the pot kept by the venue's society (burned when the venue is public or has none). `challengeRadius`: a free station of the game must be this close to both players |
| `Config.Betting` | table | `window = 20`, `min = 50`, `max = 10000`, `houseCut = 0.05`, `radius = 25.0`, `games = { armwrestle, boxing, tennis, pingpong, volleyball = true; streetball = false }` | Spectator betting. The book opens only for a match between 2 or more players with spectators inside `radius`, and when it opens the match goes live after `window` seconds. NPC matches and tournament matches are never bettable. `houseCut` is the share of the whole pool |
| `Config.Spectate.radius` | number (m) | `25.0` | Spectator radius |

### Arm wrestling (`Config.Games.armwrestle`)

| Key | Default | Description |
|---|---|---|
| `modes` | `duel` (2 players) | |
| `tickMs` | `100` | Server tick |
| `maxTapsPerSecond` | `13` | Faster taps are clamped, macros gain nothing |
| `base`, `strengthWeight` | `0.55`, `0.9` | Force per tap, plus Strength / 100 x `strengthWeight` |
| `gripCost`, `gripRegen` | `0.022`, `0.05` | Grip drained per tap (Stamina lowers it up to 50 %) and regained per tick while not tapping |
| `k` | `0.012` | Bar movement per force unit |
| `timeout`, `countdown` | `45`, `3` | Seconds |
| `skillGain`, `gains` | `0.0`; winner strength 0.25, loser strength 0.15 | Rewards |
| `seat`, `anim` | | Seat offsets and the `mini@arm_wrestling` clips |
| `npc` | `enabled = true`, `gainScale = 0.5` | Levels `rookie`, `regular`, `bouncer`, `champion` with `model`, `strength` (20 / 45 / 70 / 92), `stamina` (20 / 45 / 65 / 88), `rate` taps per second (5.5 / 7.5 / 9.0 / 10.5), `rest`, `resume` (grip thresholds). No stake, no bets, no leaderboard |

### Streetball (`Config.Games.streetball`)

| Key | Default | Description |
|---|---|---|
| `modes` | `practice` (1), `contest` (1), `horse` (2-4), `oneonone` (2) | |
| `oneonone` | `target = 11`, `arc = 6.75`, `shotClockMs = 12000`; steal: `stealRange 1.7`, `stealBase 0.3`, `stealFront 0.1`, `stealSkill 0.15`, `stealMax 0.55`, `stealCooldownMs 1800`; block: `blockRange 2.0`, `blockBase 0.2`, `blockClose 0.45`, `blockSkill 0.15`, `blockMax 0.75`, `blockAirMs 1000`, `blockEarlyMs 450`, `blockCooldownMs 1200`; `contestRange 1.5`, `contestFactor 0.75` | First to `target`, shots from beyond `arc` metres count 2 |
| `rimHeight`, `rimOffsets` | `3.05`; `prop_basketball_net = { 0.0, -1.08, 3.05 }` | Rim position per hoop model; `/lsrim` stores a per-station override |
| `maxShotDistance` | `11.0` m | |
| `curve` | `{ 1.5, 0.82 }, { 4.6, 0.6 }, { 6.75, 0.4 }, { 9.0, 0.22 }, { 11.0, 0.1 }` | Make chance by distance (metres) at skill 0 |
| `quality`, `perfectMake`, `perfectDropPerMeter`, `skillBonus` | `perfect 1.3, good 1.0, miss 0.25`; `0.97`; `0.025`; `0.45` | Release quality scales, perfect make chance, loss per metre, skill 100 = x1.45 |
| `hold` | `fillMs 1100`, `zone 0.2`, `perfect 0.38`, `windowMs 4500` | Release meter |
| `contest` | `seconds 60`, `racks 5`, `perRack 5`, `spotRadius 1.6`, `arcDistance 6.75` | 3-point contest |
| `horseWord`, `horseSpotRadius`, `practiceShots` | `'HORSE'`, `1.4`, `15` | |
| `skillGain` | `make 0.06`, `contest 0.8`, `win 0.9` | Basketball skill |
| `anim` | `aty_ls_basketball`: `dribble`, `hold`, `shot` (`shoot`), `steal` (`reach`), `block`, `layup`; `shotReleaseMs 620`, `layupReleaseMs 430` | Custom clips and their release times |
| `layup` | `range 2.4`, `make { perfect 0.96, good 0.8, miss 0.3 }`, `npcDrive 0.3` | Shots from this close are layups |
| `npc` | `enabled = true`, `gainScale = 0.5` | Levels `rookie`, `hooper`, `hustler`, `legend`: `skill` 10 / 35 / 60 / 88, `perfect` and `good` release odds, `speed` (m/s), `range` (shot distances), `steal`, `block`, `reactMs` |

### Boxing (`Config.Games.boxing`)

| Key | Default | Description |
|---|---|---|
| `modes` | `bout` (2) | |
| `rounds`, `roundSeconds`, `restSeconds` | `3`, `60`, `15` | |
| `fightHealth`, `koHealth`, `restHeal` | `500`, `300`, `40` | Health pool during a fight, KO threshold (200 damage taken), health back between rounds. Health returns to the pre-fight value afterwards |
| `ringOutSeconds`, `tickMs` | `8`, `250` | |
| `defenseMax` | `0.15` | Boxing skill 100 = 15 % less melee damage taken |
| `pvp` | `punch 13`, `strengthWeight 0.5`, `skillWeight 0.3`, `hitCooldownMs 380` | Player vs player: each punch is counted on the server from the attacker's weapon damage event (OneSync; fists only, within 2.6 m, facing the opponent, one per `hitCooldownMs`) and deals `punch` x (1 + Strength x `strengthWeight`) x (1 + Boxing x `skillWeight`) x the defender's `defenseMax` reduction. The KO and the decision come from this count, not from the fighters' own health |
| `skillGain`, `gains` | `win 1.2, lose 0.6, ko 0.4`; winner stamina 0.3 + strength 0.2, loser stamina 0.25 + strength 0.1 | |
| `npc` | `enabled`, `gainScale = 0.5`, `punch 13`, `strengthWeight 0.5`, `skillWeight 0.3`, `hitCooldownMs 420`, `reach 1.7`, `guardFactor 0.3`, `windupMs 320` | Levels `rookie`, `brawler`, `heavy`, `champ`: `rating`, `rate` (punches per second in reach), `accuracy`, `damage`, `guard`, `speed` |

### Rally games: tennis, table tennis, beach volleyball

`Config.Games.tennis`, `Config.Games.pingpong` and `Config.Games.volleyball` run on one rally engine (`server/rally.lua`). The server plans every shot and judges the timing. There are two flight models:

- Free movement (`free = true`: tennis and volleyball): the player runs inside a receive box, aims with the camera, and the flight time of a shot is the distance divided by `ballSpeed` for the shot kind (`serve`, `good`, `perfect`, `power`), never below `minFlightMs`. A long rally shortens the flight by up to 15 %.
- Fixed ends (table tennis): the flight time is picked from `flightMs` (`serveMs` for a serve) and scaled by `goodFactor`, `perfectFactor` and `powerFactor`.

`flightMs`, `serveMs`, `goodFactor`, `perfectFactor` and `powerFactor` are also present in the tennis and volleyball tables, but the engine does not read them while `free = true`.

| Key | Tennis | Table tennis | Beach volleyball | Description |
|---|---|---|---|---|
| `modes` | `duel` | `duel` | `duel` (2), `doubles` (4) | With an NPC level every empty slot, a volleyball teammate included, is a bot |
| `scoring` | `'tennis'`, `gamesToWin 2` | `'points'`, `points 11`, `winBy 2`, `serveEvery 2` | `'points'`, `points 15`, `winBy 2`, `serveRule 'winner'` | Tennis: 0-15-30-40 with deuce, serve swaps per game. Volleyball: the team that wins the point serves and rotates its server |
| `reach` | `1.9` | `0.42` | `1.6` | Hit reach in metres |
| `ends` / `layout` | baselines at +-11 m | +-1.95 m | `layout` slots around the net (duel +-4.2 m) | Player spots relative to the station. Tennis and volleyball stations stand on the net centre |
| `perfectMs`, `goodMs` | `75`, `175` | `65`, `150` | `120`, `280` | Timing windows around the ball's arrival, ms. Larger = easier |
| `minFlightMs` | `820` | `480` | `1200` | Shortest allowed flight |
| `serveWaitMs` | `7000` | `6000` | `7000` | The server serves for you after this many ms |
| `pointPauseMs` | `2200` | `1700` | `2300` | Pause between points |
| `leaveDistance` | `6.0` | `3.5` | `4.5` | A player who walks further than this (plus a 1.5 m margin) from their spot forfeits, metres |
| `gains` | winner stamina 0.3, lung 0.2; loser 0.22, 0.15 | winner mind 0.25, stamina 0.1; loser 0.18, 0.08 | winner stamina 0.32, strength 0.12; loser 0.24, 0.08 | Stat gains |
| `court` | `halfWidth 4.2`, `halfLength 11.9` | - | `halfWidth 4.0`, `halfLength 8.0` | Court size (free movement) |
| `runSpeed` | `6.5` | - | `5.8` | Running speed, m/s (free movement) |
| `ballSpeed` | `serve 11.0`, `good 9.5`, `perfect 11.0`, `power 14.0` | - | `serve 6.0`, `good 5.6`, `perfect 6.5`, `power 8.5` | Ball speed in m/s per shot kind (free movement). Higher = faster ball, less time to react |
| `contactMs` | `serve 925`, `default 230` | - | `vb_bump 330`, `vb_set 330`, `vb_spike 470`, `vb_serve 600` | Milliseconds from the start of a swing clip to the moment of contact. The ball stays in the hand until then and the server adds it to a serve's flight. Tied to the clips: change only when you change them (`anims/gen_volley.mjs`) |
| `serveToss` | `releaseMs 100`, `lift 0.8` | - | `releaseMs 300`, `lift 0.35`, `hit` | Where the serve toss leaves the hand and how high it rises |
| `box` | `lateral 4.6`, `depth 3.5`, `speed 3.0`, `animRate 1.1` | - | `lateral 2.6`, `depth 2.8`, `moveSpeed 1.0`, `speed 1.8`, `animRate 1.15` | Receive box around each slot (metres each way), bot movement speed (m/s), step animation rate; volleyball `anim` lists the `vb_ready` / `vb_step_*` clips |
| `flightMs`, `serveMs` | - | `{ 820, 1050 }`, `950` | - | Table tennis flight time (random in range) and serve flight, ms. Smaller = faster |
| `goodFactor`, `perfectFactor`, `powerFactor` | - | `0.93`, `0.84`, `0.7` | - | Table tennis: multiplies the flight for good, perfect and power returns |
| `net` | `aty_ls_tennis_net` (not spawned when the map has `prop_tennis_net_01`) | - | `aty_ls_vb_net` | Static net models. GTA has no volleyball net |
| `racket`, `ballProp`, `anim` | | racket at `scale = 0.45` | `anim.dict = 'aty_ls_volley'` | Props and clips |
| `npc` | `enabled`, `gainScale 0.5` | same | same, plus `models` per level | Levels `rookie`, `club`, `coach`, `pro`: `perfect` 0.10 / 0.22 / 0.35 / 0.50, `good` 0.62 / 0.62 / 0.55 / 0.44, `power` 0.05 / 0.12 / 0.20 / 0.30 (fast balls lower the odds) |

## config/tablegames.lua and config/tablegames_*.lua

| Option | Description |
|---|---|
| `Config.TableView` | Seated player's camera over the table (`cam = { back 0.05, up 1.05, lookAt -0.1, fov 55 }`) and `topZ = 0.84` (table top height when it can't be measured) |
| `Config.TableModels` | `card` (runtime texture dictionary `aty_lc_cards`, `images/cards/%s.png`), `board` (optional model `aty_ty_board`, else `images/board/board.png`), `token` (`aty_ty_token_%d` with chip fallbacks), `house`, `hotel`, `die` |
| `Config.TableSeating` | `seats = 6`, `perGame = { chess = 2, checkers = 2, batak = 4, pisti = 4 }` (seats and chairs for those games), `radius = 1.0`, `chair = 'prop_chateau_chair_01'`, `sitZ = 0.5`, `sitBack = 0.0`, `leaveDistance = 4.0` (a player this far from the table is dropped), the seat `scenario`, bot seat offsets. If you use another table model, set `radius` to its edge + about 0.2 m and the camera `back` values in `Config.TableView` / `Config.TableBoardView` with it |
| `Config.TableBots` | `enabled = true`, `counts = { 1, 3, 5 }`, levels `easy` / `smart`, per-game overrides (chess and checkers: 1 bot, `easy` / `normal` / `hard`), `think = { 900, 1900 }` ms, `react = { 1200, 2600 }` ms, `gainScale = 0.5`, names and models. Games with bots take no stakes and count no wins |
| `Config.TableBoardView`, `Config.TableCardView` | Where the chess / checkers boards and the 52-card games draw on the table (metres, screen fractions, blackjack layout) |

Rules per game (all in seconds unless noted):

| Game | Key defaults |
|---|---|
| Last Card (`Config.Games.lastcard`) | 2-6 players, `handSize 7`, `turnSeconds 30`, `afkStrikes 3`, `lastCardPenalty 2` cards, `timeLimit 900` s (then the lowest hand score wins), `points { number 0, action 20, wild 50 }`, `wildFourOnlyIfNoColor true`, gains mind 0.3 / 0.12 |
| LS Tycoon (`Config.Games.tycoon`) | Modes `quick` (20 rounds or 25 minutes) and `classic` (cap 200 rounds / 120 minutes), 2-6 players. `startCash 1500`, `payday 200`, `jailFine 50`, `jailTries 3`, `turnSeconds 45`, `afkStrikes 3`, `mortgageRate 0.5`, `unmortgageRate 1.1`, `houseSellRate 0.5`, `transitRent { 25, 50, 100, 200 }`, `utilityFactor { 4, 10 }`. `board` (40 squares with price, build cost and rents), `fortune` / `community` card decks, gains mind 0.4 / 0.15 |
| Chess (`config/tablegames_chess.lua`) | `turnSeconds 120`, `afkStrikes 2`, `drawCooldown 2`, `drawAcceptBehind 150`, `maxHalfMoves 100`, bots `easy` (depth 1, noise 170), `normal` (depth 2, noise 25), `hard` (depth 3), `yieldNodes 400`, `qdepth 6`, gains mind 0.35 / 0.15 |
| Checkers (`config/tablegames_checkers.lua`) | `turnSeconds 90`, `afkStrikes 2`, `drawMoves 40`, `drawCooldown 2`, `drawAcceptBehind 120`, bots `easy` (random), `normal` (depth 3), `hard` (depth 5), `eval { man 100, king 160, advance 3, guard 4 }`, gains mind 0.3 / 0.12 |
| Batak (`config/tablegames_batak.lua`) | Modes `quick` (4 hands) and `classic` (8 hands), exactly 4 players (bots fill seats), `minBid 5`, `maxBid 13`, `turnSeconds 30`, `afkStrikes 3`, `scoredSeconds 7`, gains mind 0.4 / 0.15 |
| Pisti (`config/tablegames_pisti.lua`) | Modes `duel` (2) and `four` (4), `target 0` (one deck decides), `turnSeconds 25`, `afkStrikes 3`, `scoredSeconds 7`, `points { mostCards 3, twoClubs 2, tenDiamonds 3, ace 1, jack 1, pisti 10, jackPisti 20 }`, gains mind 0.35 / 0.12 |
| Blackjack (`config/tablegames_blackjack.lua`) | Modes `quick` (5 rounds) and `long` (10 rounds), 1-5 players, `decks 6`, `reshufflePct 0.25`, `practiceChips 1000`, `minBetPct 0.01`, `maxBetPct 0.5`, `betSeconds 20`, `turnSeconds 25`, `afkStrikes 3`, `roundPause 6`, `naturalPays 1.5`, `maxHands 4`, `splitByValue false`, `doubleAfterSplit true`, dealer seat 4, gains mind 0.3 / 0.12. A staked match cashes chips out at the end and takes `Config.Wagers.houseCut` of the profit |

## config/hobbies.lua

### Busking (`Config.Busking`)

| Key | Default | Description |
|---|---|---|
| `item` | `'guitar'` | Item that starts busking where you stand (nil = stations only) |
| `hearRadius` | `35.0` m | Listeners within this distance hear the notes |
| `minSpacing` | `22.0` m | Distance to another busker |
| `noBuskZones` | `{}` | `{ { coords = vector3(...), radius = 50.0 }, ... }` where busking is refused |
| `hitMs`, `perfectMs`, `leadMs` | `170`, `70`, `2200` | Note judgement windows and the delay before the first note |
| `tip` | `min 5`, `max 2500`, `cooldown 10` | Player tips ($ and seconds between tips from one player) |
| `npc` | `enabled = true`, `everySeconds = 30`, `min = 4`, `max = 14`, `musicBonus = 1.0`, `minAccuracy = 0.55`, `perHour = 250` | NPC tips: one tick per running song every `everySeconds`, `min`-`max` dollars per tick at 100 % accuracy and Music 0, up to x(1 + `musicBonus`) at Music 100, only above `minAccuracy`, capped at `perHour` per character per hour |
| `skillGain`, `mindGain` | `0.6`, `0.15` | Music points per song at 100 % accuracy; Mind points |
| `anim`, `prop`, `caseModel`, `caseOffset` | | Guitar clip and prop, case prop |
| `songs` | 7 songs | `{ id, title, bpm, notes }`, see the recipe below |

### Painting (`Config.Painting`)

| Key | Default | Description |
|---|---|---|
| `width`, `height` | `480`, `360` | Canvas size in pixels |
| `maxBytes`, `thumbMaxBytes` | `220000`, `16000` | Largest accepted image / thumbnail (data URL characters, about 160 KB for the image) |
| `titleMax` | `40` | Title length (at most 64, the column size) |
| `minSeconds` | `30` | A session shorter than this is refused |
| `perDay` | `5` | Paintings per character per day |
| `canvasItem`, `paintingItem`, `sketchbookItem` | `'canvas'`, `'painting'`, `'sketchbook'` | Items. `canvasItem = nil` makes painting free. A canvas used from the inventory paints where you stand; with a `sketchbookItem` you can also paint anywhere, but a canvas is still needed while `canvasItem` is set. `sketchbookItem = nil` turns the sketchbook off |
| `palette`, `brushes` | 24 colours, `{ 2, 4, 8, 14, 24, 40 }` | Studio colours and brush sizes |
| `previewEverySeconds` | `20` | Live preview to watchers (at least 5) |
| `gallery` | `base = 60`, `perSkill = 4`, `max = 520`, `perDay = 3` | Gallery sale price = `base + artist's Art x perSkill`, capped at `max`; sales per seller per day |
| `skillGain`, `saleSkillGain` | `1.0`, `0.5` | Art points per finished painting and per sale |
| `anim`, `props` | | Clipboard pose and props |
| `reportWebhookAt` | `1` | Send the `art` webhook on the Nth report of an artwork |

## config/social.lua

| Option | Default | Description |
|---|---|---|
| `Config.Coaching.certs` | `fitness`: fee 2500, requires strength 60 + stamina 60, exam `bench`, classes `bench` / `pushups` / `situps`; `yoga`: fee 2000, requires mind 60 + lung 40, exam `yoga`; `boxing`: fee 3000, requires boxing 60 + strength 50, exam `bag`. All `pass = 0.8` | Certificates (`fee` in dollars, `requires` stat or skill minimums, `exam` exercise, `pass` quality needed, `classes` exercises the holder may teach) |
| `Config.Coaching.class` | `maxMembers 8`, `priceMin 0`, `priceMax 2500`, `radius 15.0`, `joinSeconds 45`, `gainMult 1.5`, `energyMult 0.75`, `venueCut 0.15`, `trainerGains { mind 0.25 }`, `cooldownMinutes 5` | Paid classes. `venueCut` goes to the venue society when held in an owned venue |
| `Config.Tournaments` | `games`: `armwrestle` (`duel`), `boxing` (`bout`), `streetball` (`horse`); `sizes { 4, 8, 16 }`; `maxFee 10000`; `maxSponsor 250000`; `split { 0.7, 0.3 }`; `callSeconds 180`; `venueRadius 60.0`; `organizers {}`; `adminSponsorFree true`; `trophyItem 'trophy'`; `medalItem 'medal'` | `split` is the prize share of 1st and 2nd place. `organizers` = `{ [job name] = lowest grade }` of jobs that may create tournaments besides admins |
| `Config.Weekly` | `enabled true`, `rewardTop 3`, `items { 'trophy', 'medal', 'medal' }`, `money { 2500, 1000, 500 }` | Paid every Monday 00:00 server time for each metric of `Config.WeeklyRewardMetrics` to its top `rewardTop`. Money goes to `Config.PayoutAccount`; 0 disables it |

## config/records.lua, config/achievements.lua, config/items.lua

| Option | Default | Description |
|---|---|---|
| `Config.Records` | 12 metrics: `stat_strength`, `stat_stamina`, `stat_lung`, `stat_mind`, `aw_wins`, `tpc_best`, `horse_wins`, `box_wins`, `box_kos`, `busk_tips`, `art_sales`, `classes` | Each: `id`, `label`, `mode` (`set` current value, `max` best, `min` best time, `add` running total), `fmt` (`int`, `dec`, `money`, `time`), `weekly` (also kept per ISO week), `icon`. Route best times are added automatically as `route:<id>` |
| `Config.WeeklyRewardMetrics` | `aw_wins`, `tpc_best`, `horse_wins`, `box_wins`, `busk_tips` | Metrics whose weekly top players get `Config.Weekly` rewards |
| `Config.BoardCaps` | `aw_wins 2`, `box_wins 2`, `box_kos 2`, `horse_wins 2`, `busk_tips 500` | Per source and day: wins against the same opponent (or HORSE group) and dollars tipped by the same player count toward the leaderboard only up to these amounts (profile counters and achievements still count everything) |
| `Config.Achievements` | 29 entries | `{ id, icon, cond, title }`. `cond` is one of `{ counter = 'name', gte = n }`, `{ stat = 'name', gte = n }` (stat or skill), `{ allStats = n }`, `{ record = 'metric', gte = n }`. `title = true` lets the player wear it as a title. Texts come from the locale files |
| `Config.Consumables` | `protein_shake`, `energy_drink`, `sports_drink`, `muscle_balm` | Per usable item: `buff`, `energy` (points added), `soreness` (negative heals), `curesStrain`, `clearsExhausted`, `needs` (`hunger`, `thirst`, `stress`), `perDay` (uses per day), `anim` (key of `Config.ItemAnims`), `prop`. Every key of this table is registered as a usable item at start |
| `Config.ItemAnims` | `drink`, `balm` | `dict`, `clip`, `ms` (duration), `bone`, `pos`, `rot` |
| `Config.Items` | `yogaMat = 'yoga_mat'`, `trophy = 'trophy'`, `medal = 'medal'` | Item names used by other systems |

## server/config.lua and server/open.lua

`server/config.lua` (never sent to clients):

| Option | Default | Description |
|---|---|---|
| `ServerConfig.WebhookName` | `'ATY Lifestyle'` | Name shown on Discord messages |
| `ServerConfig.Webhooks` | all `''` (off) | Discord webhook URLs: `wager`, `bet`, `tournament`, `art`, `admin`, `flag` |
| `ServerConfig.WagerThreshold` | `5000` | Pots at or above this go to the `wager` webhook |
| `ServerConfig.BetThreshold` | `10000` | Betting pools at or above this go to the `bet` webhook |

`server/open.lua` holds the hooks `Open.DrunkLevel(src)`, `Open.CanOpenApp(src)`, `Open.OnStrain(src, minutes)`, `Open.IsMedic(src)` and `Open.CanStartActivity(src, kind)`. Change the bodies, keep the return types.

## Optional keys (read by the code, not in the shipped files)

These are read with a built-in default. Add them to the table to change them.

| Key | Default | Meaning |
|---|---|---|
| `Config.Busking.freeMinutes` | `15` | Length of a keyboard free-play session |
| `Config.Painting.previewMaxBytes` | the larger of `thumbMaxBytes x 5` and `80000` | Largest live-preview image |
| `Config.Painting.watchRadius` | `12.0` m | Spectators of a painting session |
| `Config.Painting.showRadius` | `5.0` m | "Show to nearby" radius of a painting item |
| `Config.Painting.sketchRadius` | `4.0` m | How far you may move from the spot where a sketchbook or carried-canvas session started |
| `Config.Painting.maxMinutes` | `30` | Longest painting session |
| `Config.KeyLabels` | none | Table `{ [key name] = 'label' }` that overrides how a key name is shown in hints |

## What is stored in the database

Changing these in the config does not change data that is already saved:

- Stations (`aty_lifestyle_stations`): the venue `stations` lists are only a seed. Change a station in game, or `lifestyle_reseed` after editing the seed.
- Venue prices a boss has set (`aty_lifestyle_venues`) win over `passes` and `shop` in the config for that price.
- Routes recorded in game (`aty_lifestyle_routes`). Routes in `Config.Routes` are read from the config at every start.
- Profiles, records, achievements, memberships, paintings, tournaments, ledger.

## Recipes

### Change prices and cuts

- Wager cut and limits: `Config.Wagers.houseCut` (0.05 = 5 % of the pot), `Config.Wagers.min`, `Config.Wagers.max` in `config/games.lua`.
- Spectator bet cut and limits: `Config.Betting.houseCut`, `min`, `max`, and the games that allow bets in `Config.Betting.games`. `Config.Modules.betting = false` removes betting entirely, `Config.Modules.wagers = false` allows friendly matches only.
- Pass and shop prices of an owned venue: `passes` and `shop` of the venue in `config/venues.lua`. They are defaults: the boss changes them in the app, and a price the boss has saved wins over the config.
- Gallery sale price: `Config.Painting.gallery` (`base`, `perSkill`, `max`). With the defaults an artist with Art 50 sells for 60 + 50 x 4 = 260.
- Certificate fees: `Config.Coaching.certs.<id>.fee`; class price range `Config.Coaching.class.priceMin` / `priceMax`; the venue's share `venueCut`.
- Tournament fee and sponsor limits and prize split: `maxFee`, `maxSponsor`, `split` in `Config.Tournaments`. Weekly prizes: `Config.Weekly.money`.
- Pay from the bank instead of cash: `Config.MoneyAccount = 'bank'`.

### Turn NPC tips off

In `config/hobbies.lua` set `Config.Busking.npc.enabled = false`. Player tips stay on. To keep NPC tips but make them smaller, lower `perHour` (cap per character per hour) or `max`.

### Turn a feature off

Set the module to `false` in `Config.Modules` (`config.lua`), for example `chess = false` or `busking = false`, and restart the resource. Its stations stop spawning and the admin panel no longer offers them.

### Change game speed and feel

- Tennis and beach volleyball ball speed: `ballSpeed` (`serve`, `good`, `perfect`, `power`, m/s) in `Config.Games.tennis` / `Config.Games.volleyball`. Higher is a faster ball with less time to react. `minFlightMs` is the floor, and a long rally shortens the flight by up to 15 %.
- Table tennis ball speed: `flightMs` and `serveMs` of `Config.Games.pingpong` (smaller = faster), with `goodFactor`, `perfectFactor`, `powerFactor`. The same keys in the tennis and volleyball tables are not read.
- Timing difficulty of every rally game: `perfectMs` and `goodMs` (larger = easier).
- `contactMs` is the moment of ball contact inside each swing clip. Leave it unless you replace the clips (volleyball values come from `anims/gen_volley.mjs`).
- `box` (`lateral`, `depth` in metres, `speed` in m/s) sets how far a player or bot can move around its slot. A bigger box makes balls easier to reach.
- Arm wrestling: `maxTapsPerSecond`, `base`, `gripCost`, `k`, `timeout` in `Config.Games.armwrestle`. Boxing: `rounds`, `roundSeconds`, `koHealth`, `fightHealth`. Streetball 1v1: `target`, `shotClockMs`. Table games: `turnSeconds` per game.
- NPC difficulty: the `npc.levels` of each game (for example `perfect` / `good` / `power` odds for rally bots, `rate` / `accuracy` for boxing).
- After any change run `lifestyle_rally_sim`, `lifestyle_streetball_sim` or `lifestyle_boxing_sim` to check that a whole game still ends with `PASS`.

### Add a gym station type

A new type that reuses an existing exercise needs only config:

1. In `config/stations.lua` add an entry to `Config.StationTypes`, for example a second bench model:
   `bench_alt = { label = 'st_bench_alt', icon = 'bench', category = 'fitness', module = 'fitness', model = 'prop_weight_bench_02', radius = 1.4, exercises = { 'bench' } },`
2. Add the label key `st_bench_alt` to `locales/ui/common.en.json` and `common.tr.json` (without it the key itself is shown).
3. Optional: list the map props it may snap onto in `Config.SnapModels.bench_alt`.
4. `restart aty_lifestyle`, then place it with `/lsplace bench_alt` or the admin panel. Calibrate the pose with `/lspose`.

A type with a new game or action (a minigame that does not exist yet) needs code, not only config.

### Add a station to a venue

Add `{ type = '<type>', coords = vector4(x, y, z, heading), data = { spawnProp = false } }` to the `stations` list of the venue in `config/venues.lua` and run `lifestyle_reseed` (refused while matches or sessions run), or place it in game with `/lsplace <type> <venue>`; in game placement is the normal way after the first start.

### Add a route

- In game: `/lsroute record <jog|swim|bike> <name>`, walk the route and press E at each checkpoint (BACKSPACE removes the last, ENTER saves, X cancels). The route is stored in the database and a start-line station is placed at the first checkpoint.
- In config: add an entry to `Config.Routes` in `config/routes.lua` with `label`, `kind` and at least 2 `checkpoints` (vector3, a few metres of error are tolerated: checkpoints match on x / y within `Config.RouteRules.radius`). Then place a `route` station whose `data.route` is the route id, either in the `stations` list of a venue (`data = { route = 'my_route' }`, then `lifestyle_reseed`) or from the seed layout as `vespucci_jog` does at Muscle Beach.
- Speed limit per kind: `Config.RouteKinds.<kind>.maxSpeed`. A split between two checkpoints that would need more than 1.15 x `maxSpeed` over the straight line ends the run and is flagged.

### Add a venue or a business

`Config.VenueShop = { minPriceShare = 0.5, buyMargin = 15.0 }`: the boss can't price a shop item below half its config price, and buyers must be inside the venue (its `radius` + `buyMargin` metres).

Add an entry to `Config.Venues` with `label`, `coords`, `radius`, `public = true` and a `stations` list. For a paid business also set `public = false`, `owner = { job, bossGrade, society }`, `passes`, `shop`, optionally `classes` and `exams`; the job and the society account must exist (INSTALL.md section 6). Then place its stations in game with the venue id.

### Add or change a usable item

Add an entry to `Config.Consumables` (for example `{ energy = 15, needs = { thirst = 20 }, anim = 'drink', prop = 'prop_energy_drink' }`), create the item in your inventory so that the inventory does not remove it on use, because the resource removes it itself (INSTALL.md section 3), and restart. To sell it in a venue add it to that venue's `shop`.

### Add a busking song

Add to `Config.Busking.songs`: `{ id = 'myline', title = 'My Song', bpm = 100, notes = 'C4 D4 E4:2 R G4:0.5' }`. Notes are space-separated `NOTE[:beats]` tokens (`C4` = middle C, `#` sharp, `b` flat, `R` rest, default 1 beat, each token at most 8 characters). Use public-domain melodies only.

### Change the language or texts

`Config.Language = 'tr'` switches to Turkish. To change a text edit the key in `locales/<lang>.json` (messages from the server) or `locales/ui/*.<lang>.json` (what the NUI shows). Add a language by copying the `en` files to a new code and set `Config.Language` to it; keys you do not translate fall back to English.
