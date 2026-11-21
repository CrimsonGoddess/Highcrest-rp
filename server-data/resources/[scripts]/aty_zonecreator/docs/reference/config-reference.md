# config.lua Reference

Every option, with its default. `config.lua` is in `escrow_ignore`, so it survives
updates. Restart the resource after changing it.

## General

| Key | Default | Description |
| --- | --- | --- |
| `Config.Debug` | `true` | Print decision/apply steps to console + F8. **Set `false` in production.** |
| `Config.Language` | `'en'` | Panel + notification language: `'en'` or `'tr'`. See [Localization](../guide/localization.md). |
| `Config.ExampleHooks` | `true` | Load the demo integration handlers in `examples/`. Turn off once you wire your own. |
| `Config.DefaultNotify` | `true` | Show a default enter/exit notification when a zone has no custom message. |

## Command & permissions

| Key | Default | Description |
| --- | --- | --- |
| `Config.Command` | `'zonemanager'` | Command that opens the panel. |
| `Config.AcePermission` | `'command.zonecreator'` | ACE object checked first. |
| `Config.QBPermissions` | `{ 'admin', 'god' }` | QBCore permissions that grant access. |
| `Config.ESXGroups` | `{ 'admin', 'superadmin' }` | ESX groups that grant access. |
| `Config.Roles` | *(qb/esx maps)* | Framework value → role (`superadmin`/`admin`/`moderator`). |
| `Config.ActionRoles` | `{ kick='admin', ban='admin', kill='admin', zoneban='admin' }` | Minimum role per sensitive action. |

See [Permissions & Roles](../getting-started/permissions.md).

## Timings (ms)

| Key | Default | Description |
| --- | --- | --- |
| `Config.CheckInterval` | `400` | Zone enter/exit check while near a zone. |
| `Config.CheckIntervalFar` | `1500` | Check interval while near no zone (adaptive sleep). |
| `Config.PositionInterval` | `1000` | Player position broadcast while the panel is open. |
| `Config.SaveCooldown` | `500` | Zone-save rate limit per source. |

## Performance

| Key | Default | Description |
| --- | --- | --- |
| `Config.BBoxMargin` | `200.0` | "Near" tolerance (bbox + metres). |
| `Config.PlayerCacheTTL` | `10000` | Server-side name/job cache lifetime. |
| `Config.WebhookCooldown` | `1000` | Minimum webhook interval per zone. |

## Integrations

```lua
Config.Integrations = {
    onPhoneLock       = nil, -- function(locked) ... end
    onWeatherOverride = nil, -- function(taking) ... end  (taking=true → we apply; false → hand back)
}
```

Inventory/voice/phone are otherwise **auto-detected** — see [Dependencies](../getting-started/dependencies.md).

## Weather sync adapters

```lua
Config.WeatherSyncs = {
    -- key   = resource name (only called when that resource is started)
    -- value = function(taking)  taking=true → pause it, false → resume it
    -- ['cd_easytime'] = function(taking) exports['cd_easytime']:PauseSync(taking) end,
}
```

Optional. Zone weather already beats **any** weather script through the built-in
hold loop; adapters just let the other script be paused so the two stop fighting.
`qb-weathersync` is handled automatically. Full explanation, templates for the
common scripts and a patch recipe for scripts with no pause API:
[Weather Script Compatibility](../guide/weather-compatibility.md).

## Trigger security

```lua
Config.TriggerPrefixes = { 'aty_zonecreator:', 'aty_zones:' }
```

Only event names starting with these prefixes can be fired by a zone trigger. Add
your own; **never** make it broad (`''` or `'qb-'` removes all protection). See
[Trigger & State Hooks](../developer/triggers-and-hooks.md).

## Ambient sounds

```lua
Config.AmbientSounds = {
    ['Radiation Hum'] = '',   -- put a YouTube or direct-audio URL here
    ['Forest Ambience'] = '',
    -- … City Drone, Ocean Waves, Wind Howl, Club Music, Church Bells
}
Config.AmbientSoundDistance = 60.0   -- audible radius (metres)
```

Requires `aty_3dsound`. Empty URLs are skipped silently.

## Restriction HUD

```lua
Config.Hud = {
    enabled = true,
    autoCollapse = 6000,   -- ms to shrink to the pill (0 = never)
    toggleKey = 'F7',      -- default show/hide key
}
```

## Live preview (in-world boundary)

| Key | Default |
| --- | --- |
| `Config.PreviewDrawDistance` | `250.0` |
| `Config.PreviewScanInterval` | `1000` |
| `Config.PreviewWallHalfHeight` | `30.0` |
| `Config.PreviewWallAlpha` | `60` |
| `Config.PreviewFillAlpha` | `45` |
| `Config.PreviewCircleSegments` | `24` |

## Map / blips

| Key | Default | Description |
| --- | --- | --- |
| `Config.MapFillGrid` | `14` | Polygon area is filled with a grid of small blips (higher = finer, more blips). |
| `Config.MapAreaFill` | `true` | Show the zone shape on the big map. Set `false` if blips leak onto the minimap. |
| `Config.MapStyle` | `'atlas'` | Default panel map style id. See [Map Styles](../guide/map-styles.md). |
| `Config.MapStyles` | atlas + empty satellite | Panel map tile sets (Atlas / Satellite / your own). Entries without a `url` are hidden. |

## Limits

| Key | Default |
| --- | --- |
| `Config.MaxZones` | `200` |
| `Config.MaxPolyPoints` | `64` |
| `Config.MaxLabelLength` | `60` |
| `Config.MaxZoneJson` | `32 * 1024` (bytes per zone settings payload) |

## System settings (§8–13)

| Key | Description |
| --- | --- |
| `Config.VehicleClassIds` | Vehicle-class name → `GetVehicleClass` id (Traffic → Blocked Classes). |
| `Config.AnimalModels` | Species → model (+ `nocturnal`). |
| `Config.AnimalMaxPerZone` | `10` local animals at 100% density. |
| `Config.HarvestItems` | UI resource → inventory item + amount (Economy → Harvest). |
| `Config.HarvestBaseTime` | `10` seconds between harvests at rate 1x. |
| `Config.PoliceJobs` | `{ 'police' }` — counted for the robbery `cops` figure. |
| `Config.NpcSpawnWeapon` | `'WEAPON_PISTOL'` given to hostile armed NPCs. |
| `Config.NpcDespawnDelay` | `60000` ms after the zone empties. |
| `Config.NpcLeashDelay` | `6` s after all players leave, hostile NPCs calm down. |
| `Config.ScheduleInterval` | `30000` ms — scheduled-zone check. |
| `Config.IncomeInterval` | `15` min — territory income payout interval. |

## Storage

```lua
Config.Storage = 'json'   -- 'json' (zones.json) | 'oxmysql' (aty_zones table, auto-created)
```
