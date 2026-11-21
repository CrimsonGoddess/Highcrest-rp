# aty_arcade

Arcade machines for FiveM: a physical claw machine, screen cabinets, carnival and skill games, a token and ticket economy and
arcade halls players can buy and run. Built on `aty_lib`: framework, inventory, target and SQL driver are detected there, nothing
is configured per framework.

## Install

1. Start order in `server.cfg`:

   ```
   ensure aty_lib
   ensure aty_arcade_assets
   ensure aty_arcade_map        # optional: the arcade hall in Burton
   ensure aty_arcade_map_site   # optional: its outside, terrace and parking lot
   ensure aty_arcade
   ```

   `aty_arcade_assets` holds the custom machine models. Without it a few machines use stand-in props and the others stay off.
   `aty_arcade_map_site` replaces the park's collision: restart it only while no player is near the park.
2. The 10 tables are created on the first start from `sql/install.sql`. No manual import.
3. Add the 33 items and their icons to your inventory: see `install/README.md` (qb-core, ox_inventory, ESX; aty_inventory already
   has them).
4. Edit `shared/config*.lua` (language, prices, placement limits, halls, bills). The odds (claw strength, payout rate, capsule
   rarities) are in `server/config_odds.lua`: server-only, they never reach the players.
5. Admins: `Config.Admin.Levels` (framework groups, default `admin` / `god`) or the ACE `aty_arcade.admin`.
6. Photo booth: set up aty_lib's screenshot upload (a Discord webhook or a Fivemanage token). Without it the booth says so and
   does not take the fee.

## Commands and keys

| | |
|---|---|
| `/arcadecreator` | admin: halls, machines and points (office, storage, plush stand, shops, garage, supplier), with a preview |
| `/arcadeadopt [type]` | admin: the map cabinet you aim at (MLO / Gabz) becomes a playable machine |
| `/arcadetop` | the leaderboards |
| `/arcadewallet` | your tokens and tickets |
| G / H | while carrying a plush: put it down / put it back in the inventory (rebindable in the key settings) |

## Files

| Path | Purpose |
|---|---|
| `shared/config.lua` | general, economy, currencies, placement, halls, business, bills, leaderboards |
| `shared/config_machines.lua` | machine types, models, fees, kit items |
| `shared/config_claw.lua`, `config_games.lua`, `config_prizes.lua` | per-machine settings, prizes, the kiosk and the plush stand |
| `shared/config_world.lua` | fixed machines and map cabinets to adopt |
| `server/config.lua`, `server/config_odds.lua` | server-only settings and odds |
| `server/api.lua` | exports and hook events for other resources |
| `locales/` | `en` and `tr`, `Config.General.Language` picks one |
| `songs/` | the jukebox songs (CC0, see `songs/CREDITS.md`) |
| `install/` | item definitions and icons |
