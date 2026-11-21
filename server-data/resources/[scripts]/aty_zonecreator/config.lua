Config = {}

-- Diagnostic mode: prints the decision/apply steps of the zone systems to the
-- console (server + F8). Set true while troubleshooting, false in production.
Config.Debug = true

-- Language / localization. Drives BOTH the admin panel (NUI) and every in-game
-- notification (Lua). Available out of the box: 'en', 'tr'. Add more by extending
-- the dictionaries in shared/locale.lua (Lua side) and web/src/i18n/locales
-- (panel side), then rebuild the web (npm run build).
Config.Language = 'en'

-- Admin command. It is registered for everyone on every framework; the real gate is a
-- server-side admin check (framework admin role OR the ACE below). A player who is not
-- an admin just gets a "no permission" notification. You do NOT need an extra
-- `command.<name>` ACE for the command itself.
Config.Command = 'zonemanager'
Config.AcePermission = 'command.zonecreator' -- server.cfg: add_ace group.admin command.zonecreator allow
Config.QBPermissions = { 'admin', 'god' }
Config.ESXGroups = { 'admin', 'superadmin' }

-- Admin role tiers (badge in the UI + action gate on the server).
-- Detection order: ace (zonecreator.role.<role>) -> QB permission -> ESX group.
Config.Roles = {
    qb = { god = 'superadmin', admin = 'admin', mod = 'moderator' },
    esx = { superadmin = 'superadmin', admin = 'admin', mod = 'moderator' },
}
-- MINIMUM role required per action (anything unlisted: moderator is enough)
Config.ActionRoles = {
    kick = 'admin', ban = 'admin', kill = 'admin', zoneban = 'admin',
}

-- Timings (ms)
Config.CheckInterval = 400 -- client zone enter/exit check (while near a zone)
Config.CheckIntervalFar = 1500 -- while near no zone at all (adaptive sleep)
Config.PositionInterval = 1000 -- player position broadcast while the UI is open
Config.SaveCooldown = 500 -- zone save rate limit (per source)

-- Performance
Config.BBoxMargin = 200.0 -- "near" tolerance: bbox + this distance (metres)
Config.PlayerCacheTTL = 10000 -- server-side name/job cache lifetime (ms)
Config.WebhookCooldown = 1000 -- minimum webhook interval per zone (ms)

-- Script integrations (client/integrations.lua) — all AUTO-detected:
--   Inventory: ox_inventory, qb-inventory, ps-inventory, lj-inventory, qs-inventory,
--              codem-inventory, tgiann-inventory, origen_inventory, gfx-inventory, esx_inventoryhud
--   Voice:     pma-voice, mumble, saltychat, tokovoip (NetworkSetVoiceActive native)
--   Phone:     lb-phone, 17mov_Phone, gksphone, qs-smartphone (verified exports)
--              + statebag readers: codem-phone/mPhone, roadphone, yseries
-- For an unknown/custom phone, wire up your own disabler:
Config.Integrations = {
    onPhoneLock = nil, -- e.g. function(locked) exports['my-phone']:SetDisabled(locked) end
    -- Take over / hand back an external weathersync during a weather override.
    -- qb-weathersync is handled AUTOMATICALLY (DisableSync/EnableSync). cd_easytime
    -- and other syncs expose no clean third-party pause API, so hook them here;
    -- otherwise the external sync may overwrite our weather every ~10s.
    -- taking=true -> we are applying (stop the external sync); false -> hand back
    -- (return to the real server weather).
    onWeatherOverride = nil, -- e.g. function(taking) exports['cd_easytime']:PauseSync(taking) end
}

-- ── Weather sync adapters ───────────────────────────────────────────────────
-- Zone weather has to beat whatever weather/time script you run. Two mechanisms
-- work together:
--
--   1. HOLD LOOP (always on, needs no configuration). While a zone weather is
--      active it is re-asserted the moment anything moves it, so ANY script that
--      tries to write the weather back is simply overwritten. This alone makes
--      the override work with every weather resource. It runs only while you are
--      inside a weather zone, and only WRITES when it detects a change.
--   2. ADAPTERS (optional, below). If we can politely PAUSE the other script
--      while we override, the two systems stop fighting: no flicker, and its
--      clock/rain loops stop stomping on ours. qb-weathersync is handled
--      automatically (built in, verified). For anything else, add an entry here.
--
-- Key = resource name (only called when that resource is actually started).
-- Value = function(taking): taking=true -> pause it (we are taking over),
--                           taking=false -> resume it (we are handing back).
-- VERIFY the export/event name against YOUR script's own documentation before
-- enabling a line — these differ between versions and forks.
Config.WeatherSyncs = {
    -- ['cd_easytime']        = function(taking) exports['cd_easytime']:PauseSync(taking) end,
    -- ['Renewed-Weathersync'] = function(taking) exports['Renewed-Weathersync']:setPermanentWeather(taking) end,
    -- ['vSync']              = function(taking) TriggerEvent('vSync:toggleSync', not taking) end,
    -- ['av_weather']         = function(taking) exports['av_weather']:SetSyncEnabled(not taking) end,
}

-- Trigger event whitelist (Triggers -> On Enter/Exit/While Inside).
-- SECURITY: only event names STARTING with these prefixes can be fired. That way,
-- even if panel access is compromised or zones.json is tampered with, no arbitrary
-- system event (money/item/admin) can be triggered. Add your own scripts' prefix here.
-- Do NOT make the list broad ('' or a prefix like 'qb-' removes all protection).
Config.TriggerPrefixes = {
    'aty_zonecreator:',
    'aty_zones:', -- free space for your own zone integrations
}

-- Zone ambient sounds (Visual -> Ambient Sound). Played through aty_3dsound in 3D
-- at the zone centre, looped (distance falloff + wall occlusion included), and
-- stopped on exit. Enter a source URL HERE for each name in the UI:
--   · a YouTube link (watch?v= / youtu.be / shorts) OR a direct audio URL (.mp3/.ogg/stream)
-- If a name left empty is selected, no sound plays (silently skipped) — the
-- defaults are empty because we ship no audio files; add your own sources.
Config.AmbientSounds = {
    ['Radiation Hum'] = '',
    ['Forest Ambience'] = '',
    ['City Drone'] = '',
    ['Ocean Waves'] = '',
    ['Wind Howl'] = '',
    ['Club Music'] = '',
    ['Church Bells'] = '',
}
Config.AmbientSoundDistance = 60.0 -- audible radius of the ambient sound (metres)

-- Restriction HUD (minimal panel showing the active rules once inside a zone)
Config.Hud = {
    enabled = true,
    autoCollapse = 6000, -- shrinks to the minimal pill after this many ms (0 = never)
    toggleKey = 'F7', -- default show/hide keybind (players can rebind in Settings > Keys)
}

-- Live preview (drawing zone boundaries in-game)
Config.PreviewDrawDistance = 250.0 -- zones farther than this are not drawn (by bbox)
Config.PreviewScanInterval = 1000 -- proximity scan interval (ms)
Config.PreviewWallHalfHeight = 30.0 -- wall half-height relative to the player's z
Config.PreviewWallAlpha = 60 -- wall transparency (0-255)
Config.PreviewFillAlpha = 45 -- ground fill transparency (marker style)
Config.PreviewCircleSegments = 24 -- how many edges a circle is drawn with

-- Polygon area display on the map: GTA supports no native polygon blip, so the
-- polygon is filled with a grid of small square area blips (approximates the real
-- shape). Higher values are finer/sharper but use more blips. 12-18 recommended.
Config.MapFillGrid = 14

-- Show the zone area fill (shape) on the BIG map. Blips are restricted to the big
-- M map only via SetBlipDisplay(3) (the point blip never shows on the minimap/radar).
-- Because FiveM's area/radius blips can leak onto the minimap (engine limitation —
-- short-range does not work on them), set this to FALSE if you still see blips there:
--   -> only the labelled POINT remains on the map and the minimap stays fully clean.
--   -> the zone shape is still visible up close via the in-game preview (walls/marker).
Config.MapAreaFill = true

-- Panel map styles (the background map in the admin panel). The panel shows a style
-- picker when more than one style has a url; the admin's choice is remembered.
-- Zones are stored in GTA world coordinates, so switching the style never moves them.
--
-- A style is a tile set. Rules for your own tiles:
--   * url must contain {z} {x} {y} and start with https://, http:// or nui://
--     (nui://aty_zonecreator/... serves tiles you ship inside this resource)
--   * the tiles MUST follow the same grid as the default atlas: 256px tiles, z5 =
--     8192x8192 px covering the whole map, x/y starting at 0 in the top-left.
--     A set cut on any other grid will draw fine but sit in the wrong place.
--   * maxNativeZoom = the deepest zoom level your set has (default 5). Deeper
--     zooms are scaled up from it, so set it correctly or deep zoom shows errors.
-- The satellite style below is a ready-made tile set hosted on the same grid as the
-- atlas (derived from CreepPork/GTAV-Maps, MIT; see docs "Map Styles" for attribution and
-- the Rockstar Games notice). To use your own tiles instead, change its url. Only use
-- tiles you own or are licensed to use. An entry without a url is simply hidden.
Config.MapStyle = 'atlas' -- default style id (falls back to the first usable one)
Config.MapStyles = {
    { id = 'atlas', label = 'Atlas',
        url = 'https://raw.githubusercontent.com/atiysuu/mapStyles/main/styleAtlas/{z}/{x}/{y}.jpg' },
    { id = 'satellite', label = 'Satellite', maxNativeZoom = 5,
        url = 'https://raw.githubusercontent.com/atiysuu/mapStyles/main/satellite/{z}/{x}/{y}.jpg' },
}


-- Limits (never trust data coming from the client — the server validates)
Config.MaxZones = 200
Config.MaxPolyPoints = 64
Config.MaxLabelLength = 60
Config.MaxZoneJson = 32 * 1024 -- max settings payload per zone (bytes)

-- ── §8-13 system settings ───────────────────────────────────────────────────

-- Vehicle class name -> GetVehicleClass id (Traffic -> Blocked Vehicle Classes)
Config.VehicleClassIds = {
    ['Motorcycles'] = 8, ['Planes'] = 16, ['Helicopters'] = 15, ['Boats'] = 14,
    ['Commercial'] = 20, ['Emergency'] = 18, ['Military'] = 19, ['Cycles'] = 13,
}

-- Animal species -> model (Animals). Ones marked nocturnal=true spawn only at
-- night (20:00-06:00) while nightVariants is on, and at any time while it is off.
Config.AnimalModels = {
    ['Deer'] = { model = 'a_c_deer' },
    ['Boar'] = { model = 'a_c_boar', nocturnal = true },
    ['Coyote'] = { model = 'a_c_coyote', nocturnal = true },
    ['Mountain Lion'] = { model = 'a_c_mtlion', nocturnal = true },
    ['Rabbit'] = { model = 'a_c_rabbit_01' },
    ['Hawk'] = { model = 'a_c_chickenhawk' },
    ['Seagull'] = { model = 'a_c_seagull' },
    ['Dolphin'] = { model = 'a_c_dolphin' },
    ['Cat'] = { model = 'a_c_cat_01', nocturnal = true },
    ['Dog'] = { model = 'a_c_shepherd' },
}
Config.AnimalMaxPerZone = 10 -- local animals per zone at 100% density

-- Harvesting (Economy -> Harvest): UI resource -> inventory item + amount per round.
-- Interval: Config.HarvestBaseTime / harvestRate seconds (rate 1-10x).
Config.HarvestItems = {
    ['Weed'] = { item = 'weed', amount = 1 },
    ['Iron Ore'] = { item = 'iron', amount = 1 },
    ['Wood'] = { item = 'wood', amount = 1 },
    ['Wheat'] = { item = 'wheat', amount = 1 },
    ['Fish'] = { item = 'fish', amount = 1 },
    ['Oil'] = { item = 'oil', amount = 1 },
}
Config.HarvestBaseTime = 10 -- seconds between two harvests at rate 1x

-- Robbery flag: a signal for robbery scripts to read (it does not start a robbery
-- itself). On entry the 'aty_zonecreator:robberyZoneEntered' (src, zoneId, cops)
-- event fires; cops = number of online players holding these jobs.
Config.PoliceJobs = { 'police' }

-- Custom NPC spawns (NPC -> Custom Spawns)
Config.NpcSpawnWeapon = 'WEAPON_PISTOL' -- weapon given when Hostile + NPC Weapons is on
Config.NpcDespawnDelay = 60000 -- how long after the zone empties NPCs are removed (ms)
-- Leash: this many seconds after ALL players leave the zone, Hostile NPCs stop
-- attacking, calm down and return to their spawn points to patrol.
-- They turn hostile again as soon as someone enters the zone.
Config.NpcLeashDelay = 6

-- Scheduled zone check interval (Access -> Scheduled Zone)
Config.ScheduleInterval = 30000 -- ms

-- Territory income payout interval (Groups -> Territory Income; $/hour is prorated)
Config.IncomeInterval = 15 -- minutes (income = incomePerHour * interval/60)

-- Persistence: 'json' (zones.json) | 'oxmysql' (aty_zones table, created automatically)
Config.Storage = 'json'

-- Default enter/exit notification (when the zone has no custom message)
Config.DefaultNotify = true

-- Example integration hooks (examples/hooks_server.lua + hooks_client.lua).
-- These listen to the trigger events / fired events wired into the shipped demo
-- zones (Fort Zancudo, Humane Labs, Balla's, Vanilla Unicorn, Sandy Shores,
-- Pillbox Hospital) and just NOTIFY the player so you can see each hook fire.
-- Turn this OFF once you have replaced them with your own scripts (or delete the
-- two example files from fxmanifest). See examples/README.md for the full map.
Config.ExampleHooks = true

-- Map: the UI uses the same Leaflet CRS as aty_mdt (latlng = world coordinate).
-- Zone shapes are stored directly in world space — no calibration needed.
