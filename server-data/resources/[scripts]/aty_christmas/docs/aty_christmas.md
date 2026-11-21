# aty_christmas

Christmas event resource: a player with Santa rights becomes Santa Claus, flies a reindeer sleigh, drops parachuted gifts with server-rolled rewards, and admins (or an automatic timer) run a server-wide gift hunt.

## Info

| | |
|---|---|
| Resource name | `aty_christmas` |
| Frameworks | ESX / QBCore / Standalone (detected via aty_lib) |
| Database | MySQL through aty_lib `ExecuteSql` (table `aty_christmas_santas`, created automatically) |
| Lua version | 5.4 (`lua54 'yes'`) |
| Sides | Client + Server (shared `config.lua`, `locales.lua`) |
| NUI | Yes (Vue 3 + Vite, built output in `ui/`, sources in `web/`) |
| Version | 1.0.0 |

## Dependencies

| Resource | Required | Purpose |
|---|---|---|
| `aty_lib` | Yes (`dependencies` in `fxmanifest.lua`) | Framework / inventory / money / DB bridge, callbacks, target script access |
| MySQL (via aty_lib) | Yes | Persists Santa rights |
| Target script (`ox_target` / `qb-target`, through aty_lib) | Optional | Gift pickup option; without it a 3D text prompt + `E` is used |
| `aty_clothing` / `illenium-appearance` / `qb-clothing` | Optional | Clothing reload when Santa duty ends (`Config.Santa.ReloadSkin`) |
| Game build 3095+ | Yes | Vanilla gift props (`m23_2_`, `m25_2_`, `xm3_` models). The server runs `sv_enforceGameBuild 3889` |

## Installation

1. No manual SQL import. The table `aty_christmas_santas` (`identifier`, `name`, `granted_by`, `granted_at`) is created with `CREATE TABLE IF NOT EXISTS` at start.
2. Copy the `aty_christmas` folder into your resources folder.
3. `server.cfg` (`aty_lib` first):
   ```cfg
   ensure aty_lib
   ensure aty_christmas

   # admin fallback (framework permission levels are checked first)
   add_ace group.admin aty_christmas.admin allow
   ```
4. Edit `config.lua` (locale, admin levels, gifts, hunt, sleigh).
5. When streamed assets (sleigh prop, add-on ped, `peds.meta`) were added, run a plain `refresh` before `restart`, and reconnect clients: new streamed assets and `peds.meta` are only picked up on connect.
6. Grant Santa rights to a player with `santagrant <id>` or `/santaadmin`.

## Configuration

All options are in `config.lua` (kept open in escrow, together with `locales.lua` and `client/appearance.lua`).

### General

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.Debug` | boolean | `false` | Relays client diagnostics to the server console and enables `/xmassleigh`. Keep `false` in production |
| `Config.Locale` | string | `'en'` | `'en'` or `'tr'` |
| `Config.Admin.Levels` | table | `{ 'god', 'admin' }` | Framework permission levels/groups allowed to use admin features |
| `Config.Admin.Ace` | string | `'aty_christmas.admin'` | ACE fallback (`add_ace group.admin aty_christmas.admin allow`) |
| `Config.Commands.SantaMenu` | string | `'santa'` | Santa panel command |
| `Config.Commands.AdminMenu` | string | `'santaadmin'` | Admin panel command |
| `Config.Ui.MasterVolume` | number | `0.8` | NUI sound master volume |
| `Config.Ui.SnowOverlay` | boolean | `true` | Light snowfall over the Santa / admin panels |

### Keys (`Config.Keys`, rebindable in Settings > Key Bindings > FiveM)

| Option | Default | Description |
|---|---|---|
| `SantaMenu` | `F7` | Open the Santa panel |
| `HoHoHo` | `H` | Ho Ho Ho |
| `DropGift` | `G` | Drop a gift |
| `Sleigh` | `J` | Summon / board / dismiss the sleigh |
| `FlyUp` | `SPACE` | Sleigh up |
| `FlyDown` | `LCONTROL` | Sleigh down |
| `FlyBoost` | `LSHIFT` | Sleigh boost |
| `Invisible` | `K` | Toggle Santa's invisibility |
| `Bells` | `O` | Toggle the sleigh bells |

### Santa (`Config.Santa`)

| Option | Type | Default | Description |
|---|---|---|---|
| `Model` | string | `'santaclaus'` | Add-on Santa ped model |
| `FallbackModel` | string | `'mp_m_freemode_01'` | Used when `Model` is not available |
| `Outfit.components` | table | empty | `{ id, drawable, texture }` entries for the fallback ped (1 mask, 3 arms, 4 legs, 6 shoes, 8 undershirt, 11 torso) |
| `Outfit.props` | table | empty | `{ id, drawable, texture }` entries (prop 0 = hat) |
| `ReloadSkin` | boolean | `true` | Restore the character after Santa duty: native snapshot first, then the clothing script's own reload |
| `Invincible` | boolean | `false` | God mode while Santa |
| `TransformFx` | boolean | `true` | Particle burst + magic sound when becoming / leaving Santa |
| `Invisibility.Enabled` | boolean | `true` | Santa can turn invisible; a sparkle + small harmless burst (no damage) and a `poof` sound play where he vanishes / appears |
| `Invisibility.HideSleigh` | boolean | `true` | The sleigh, reindeer, reins, trail and bells vanish too, for everyone including Santa |
| `Invisibility.Cooldown` | number | `3` | Seconds between toggles (server throttled) |
| `Invisibility.SelfAlpha` | number | `130` | How transparent Santa sees himself while invisible (0-255) |

### Sleigh (`Config.Sleigh`)

| Option | Type | Default | Description |
|---|---|---|---|
| `CarrierModel` | string | `'surge'` | Hidden, silent electric car that carries the sleigh |
| `PropModel` | string | `'aty_xmas_sleigh'` | Custom sleigh prop. Vanilla fallback: `m23_2_prop_m32_sleigh_01a` with `PropRotation` z = -90 |
| `PropOffset` | vector3 | `(-0.41, 0.48, -0.20)` | Carrier driver pelvis position; the model origin is the driver pelvis |
| `PropRotation` | vector3 | `(0, 0, 0)` | Prop rotation on the carrier |
| `Reindeer.Enabled` | boolean | `true` | Spawn local reindeer peds |
| `Reindeer.Model` | string | `'a_c_deer'` | Reindeer ped model |
| `Reindeer.AnimDict` / `AnimClip` | string | `'creatures@deer@move'` / `'gallop'` | Reindeer animation |
| `Reindeer.Offsets` | vector3[] | 4 offsets (2 pairs) | Positions relative to the carrier |
| `MaxSpeed` | number | `32.0` | Cruise speed (m/s) |
| `BoostMultiplier` | number | `1.7` | Speed multiplier while boosting |
| `Acceleration` | number | `14.0` | m/s^2 |
| `VerticalSpeed` | number | `11.0` | m/s |
| `TurnRate` | number | `70.0` | deg/s |
| `SpawnHeightOffset` | number | `1.0` | Spawn height above ground next to Santa |
| `ExitMaxHeight` | number | `3.5` | Santa can only leave the sleigh this close to the ground |
| `BellsRange` | number | `120.0` | Range other players hear the bells |
| `Trail.Enabled` | boolean | `true` | Festive trail behind the sleigh, drawn by every client that sees it |
| `Trail.MinSpeed` / `FullSpeed` | number | `4.0` / `50.0` | Trail intensity goes from 0 at `MinSpeed` to 1 at `FullSpeed` (m/s) |
| `Trail.RenderDistance` | number | `300.0` | Clients farther away do not draw it |
| `Trail.Glitter` | table | `scr_indep_firework_sparkle_spawn`, red/green/gold/white, every 260 -> 90 ms | Coloured sparkles left in the air behind both runners; `offsets`, `colors`, `interval = { slow, fast }`, `scale = { min, max }` |
| `Trail.Layers` | table[] | red + green firework streaks behind the runners (`proj_indep_flare_trail`), gold sparkler (`scr_ih_club`), snow dust (`proj_xmas_snowball`) | Looped effects: `asset`, `name`, `offset` (sleigh space), optional `rot`, optional `color`, `scale = { min, max }`, optional `minT` (intensity where it appears) |
| `Trail.Burst` | table | `proj_xmas_firework` glitter, `minT = 0.7`, every 450 ms | Non-looped bursts while boosting |

### Gifts (`Config.Gifts`)

| Option | Type | Default | Description |
|---|---|---|---|
| `MaxCharges` | number | `6` | Gifts Santa can have ready |
| `RechargeSeconds` | number | `180` | One gift returns every N seconds |
| `MinInterval` | number | `12` | Seconds between two drops |
| `Lifetime` | number | `900` | Seconds a gift waits before vanishing |
| `MaxActive` | number | `40` | Safety cap on gifts in the world |
| `FallSpeed` | number | `4.5` | Fall speed with parachute (m/s) |
| `PickupDistance` | number | `2.2` | Pickup distance |
| `SantaCanPickup` | boolean | `false` | `true` lets Santa open gifts he dropped himself |
| `MaxDropHeight` | number | `400.0` | Drops from higher above ground are refused |
| `Props` | string[] | `xm3_prop_xm3_present_01a`, `m25_2_prop_m52_present_01a` | Single present models |
| `ParachuteModel` | string | `'p_cargo_chute_s'` | Parachute model |
| `Blip` | table | `Enabled = true, Sprite = 501, Color = 1, Scale = 0.65, ShowRange = 300.0` | Gift blip |
| `Pool` | table[] | 7 entries (cash, two candies, coffee, sandwich, rolex, goldchain) | Reward pool. Santa cannot choose: one entry is rolled by `weight` on the server when a gift is opened |

Pool entry fields: `type` (`'item'` or `'money'`), `name` (items) or `account` (money), `amount` (number or `{ min, max }`), `weight`, `label` (a string, or `{ en = '...', tr = '...' }` picked by `Config.Locale`).

### Ho Ho Ho (`Config.HoHoHo`)

| Option | Type | Default | Description |
|---|---|---|---|
| `Cooldown` | number | `6` | Seconds between uses (server throttled) |
| `Range` | number | `250.0` | 3D range; volume falls off with distance |
| `Global` | boolean | `false` | Everyone on the server hears it at a minimum volume |
| `GlobalMinVolume` | number | `0.15` | Minimum volume when `Global` is on |
| `Sounds` | string[] | `{ 'hohoho' }` | Sound files, one picked at random. Also shipped: `hohoho_merry`, `hohoho_tr`, `hohoho_laugh`, `hohoho_deep` |
| `Animation` | table | `anim@mp_player_intcelebrationmale@wave` / `wave` | On-foot animation |
| `VehicleAnimation` | table | `anim@mp_player_intincarwavestd@ds@` / `idle_a` | In-vehicle animation |

### Gift hunt (`Config.Hunt`)

| Option | Type | Default | Description |
|---|---|---|---|
| `Enabled` | boolean | `true` | Enable the hunt |
| `AutoIntervalMinutes` | number | `60` | Automatic start interval; `0` = admins only |
| `MinPlayers` | number | `2` | Automatic hunts wait for this many players |
| `Duration` | number | `900` | Seconds |
| `AreaRadius` | number | `140.0` | Search circle shown on the map (offset from the real spot) |
| `RevealDistance` | number | `45.0` | Gift becomes visible within this distance |
| `ClaimDistance` | number | `2.5` | Claim distance |
| `PileModels` | string[] | the two present models | Models of the gift pile built on the ground (with collision) |
| `AnnounceVoice` | boolean | `true` | Santa announces the hunt (`hunt_voice_<locale>.ogg`) |
| `BlipSprite` | number | `306` | Area blip sprite |
| `Locations` | vector3[] | 12 locations | Possible hiding spots (snapped to ground on the client) |
| `Rewards` | table[] | bank cash, `goldbar`, `diamond_ring` | Reward pool, same entry format as `Config.Gifts.Pool` |

## Exports

None. The resource registers no `exports(...)`. Internally it registers aty_lib server callbacks (for example `aty_christmas:become`, `aty_christmas:stop`, `aty_christmas:sleigh`, `aty_christmas:drop`, `aty_christmas:claimGift`, `aty_christmas:huntLocate`, `aty_christmas:huntClaim`, `aty_christmas:admin:*`), which are not a public API.

## Events

Internal events (not meant to be triggered by other resources).

| Event | Side | Description |
|---|---|---|
| `aty_christmas:sv:hoho` | Server | Ho Ho Ho request (throttled by `Config.HoHoHo.Cooldown`) |
| `aty_christmas:sv:transformFx` | Server | Relays the transform effect (throttled) |
| `aty_christmas:sv:debug` | Server | Debug relay, used when `Config.Debug` is on |
| `aty_christmas:cl:sound3d` | Client | Plays a 3D sound in the NUI |
| `aty_christmas:cl:toast` | Client | UI notification |
| `aty_christmas:cl:transformFx` | Client | Transform particle effect |
| `aty_christmas:cl:santaStopped` | Client | Santa duty ended (with reason) |
| `aty_christmas:cl:rightChanged` | Client | Santa right granted / revoked |
| `aty_christmas:cl:giftAdd` / `giftRemove` | Client | Gift sync |
| `aty_christmas:cl:huntStart` / `huntEnd` | Client | Hunt sync |
| `aty_christmas:cl:openAdmin` | Client | Opens the admin panel with data |
| `aty_christmas:cl:poof` | Client | Vanish / appear sparkle + burst (sent to nearby players) |

## Commands

| Command | Side | Who | Description |
|---|---|---|---|
| `/santa` (key `F7`) | Client | Players with Santa rights | Santa panel |
| `H` (`+xmas_hoho`) | Client | Santa | Ho Ho Ho |
| `G` (`+xmas_drop`) | Client | Santa | Drop a gift |
| `J` (`+xmas_sleigh`) | Client | Santa | Summon / board / dismiss the sleigh |
| `SPACE` / `LCONTROL` / `LSHIFT` | Client | Santa in the sleigh | Up / down / boost |
| `K` (`+xmas_invisible`) | Client | Santa | Toggle invisibility |
| `O` (`+xmas_bells`) | Client | Santa | Toggle the sleigh bells (for everyone) |
| `/santaadmin` | Server | Admin | Admin panel: grant / revoke rights, take Santa off duty, start random / here / stop a hunt |
| `santagrant <id>` | Server | Admin / console | Grant Santa rights |
| `santarevoke <id>` | Server | Admin / console | Revoke rights (also ends active duty) |
| `xmasplayers` | Server | Admin / console | List online players with right / santa state |
| `xmashunt [start/here/stop]` | Server | Admin / console | Start a hunt at a random location, at your position (`here`), or stop it |
| `/xmassleigh <x> <y> <z> <rotZ>` | Client | Only when `Config.Debug = true` | Live sleigh prop alignment; prints values to copy into config |

Admin = `Config.Admin.Levels` via the framework permission, with fallback to ACE `Config.Admin.Ace`.

## Features

- Santa rights stored per character identifier in `aty_christmas_santas`; granted and revoked by admins only.
- Santa add-on ped `santaclaus` ("Santa Claus" by JR59, `stream/santa` + `data/peds.meta` via `PED_METADATA_FILE`, textures reduced to 1024). Fallback to `mp_m_freemode_01` with `Config.Santa.Outfit`.
- Appearance snapshot taken before transforming and restored afterwards, also after a resource restart (kept in KVP); reloads `aty_clothing`, `illenium-appearance` or `qb-clothing` when present.
- Flying sleigh: custom streamed prop `aty_xmas_sleigh` (`stream/aty_xmas_sleigh.ydr` + `aty_christmas.ytyp`, `DLC_ITYP_REQUEST`) on a hidden, damage-proof `surge` carrier. Reindeer are local peds; harness and reins are part of the model.
- Gift drops with parachute, charges, recharge and minimum interval; rewards rolled server-side by weight (Santa cannot choose); labels as string or `{ en, tr }`.
- Gift pickup through the target script (via aty_lib) or 3D text + `E`.
- Gift hunt: automatic interval with `MinPlayers`, search circle offset from the real spot, exact position only revealed by the server near the gift, hot/cold meter, gift pile with collision, first claim wins.
- Ho Ho Ho with distance-based 3D volume, optional global broadcast.
- Invisibility: server-validated toggle stored in the replicated player state `atyXmasInvisible`; other players stop seeing Santa (and, with `HideSleigh`, his sleigh, trail and bells), Santa sees himself half-transparent. A sparkle + harmless burst plays for nearby players on every toggle.
- Sleigh bells toggle: player state `atyXmasBellsOff`, every client mutes that sleigh's bells. Both toggles reset when Santa duty ends.
- NUI (Vue 3 + Pinia): Santa panel, admin panel, HUD, hunt widget, snowfall. Sounds are `.ogg` files in `ui/sounds` (Ho Ho Ho voices made with Fish Audio TTS, bells and chimes synthesized).
- Locales `en` / `tr`: Lua strings in `locales.lua`, UI strings in `web/src/i18n.js`.
- Server-side throttles on drop, claim, sleigh, hunt locate/claim and Ho Ho Ho.
- Sleigh model regeneration: `tools/sleigh/build_sleigh.py` (Blender 5.1 + Sollumz 2.8, headless): `blender -b --factory-startup -noaudio --python build_sleigh.py -- <out_dir> [--render]`. The `tools/` folder is excluded from packaging, as are `web/` and `upload-config.json`.
- Escrow: `config.lua`, `locales.lua` and `client/appearance.lua` stay open (`upload-config.json`).

## Troubleshooting

| Problem | Solution |
|---|---|
| Santa ped or sleigh not appearing after adding the files | New streamed assets and `peds.meta` need a reconnect; run a plain `refresh` before `restart` when files were added |
| Sleigh invisible | The prop model is not streamed. Check `stream/aty_xmas_sleigh.ydr` and `stream/aty_christmas.ytyp`, or switch `PropModel` to the vanilla `m23_2_prop_m32_sleigh_01a` with `PropRotation` z = -90 |
| Gift props invisible | Needs game build 3095+ (`m23_2_` / `m25_2_` / `xm3_` models) |
| Santa looks like a freemode ped | `santaclaus` is not loaded (reconnect needed); the fallback ped with `Config.Santa.Outfit` is in use |
| UI in the wrong language | The UI reads `Config.Locale` from the client when it loads; set the locale and restart the resource. Reward names follow the same locale when their `label` is `{ en = , tr = }` |
| `/santaadmin` says admin only | Player needs a level in `Config.Admin.Levels` or the ACE `aty_christmas.admin` |
| `/santa` does nothing | The player has no Santa right; use `santagrant <id>` |
| Sleigh prop misaligned | Set `Config.Debug = true`, use `/xmassleigh <x> <y> <z> <rotZ>`, copy values to `PropOffset` / `PropRotation`, then set Debug back to `false` |
| Automatic hunt never starts | `Config.Hunt.Enabled`, `AutoIntervalMinutes > 0` and at least `MinPlayers` online are required |
| Rights not saved / not loaded | Check aty_lib's MySQL connection; the server log shows `could not read aty_christmas_santas` when the DB does not answer |
