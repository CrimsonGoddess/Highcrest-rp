fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'ATY Scripts'
description 'ATY Zone Creator — map-driven zone creation and management'
version '1.1.0'

shared_scripts {
    '@aty_lib/shared.lua',
    'config.lua',
    'shared/locale.lua', -- L(): localized notifications (driven by Config.Language)
    'shared/geometry.lua',
    'shared/weather.lua',
    'shared/triggers.lua', -- ZTrig: event-name whitelist filter (client+server)
}

client_scripts {
    'client/zones.lua', -- first: defines the ZC global state
    'client/integrations.lua', -- ZCInteg (inventory/voice/phone bridge)
    'client/restrictions.lua', -- unified restriction loop (ZC + ZCInteg)
    'client/preview.lua', -- defines ZCSetDebugDraw (used by nui.lua)
    'client/blips.lua',
    'client/weather.lua', -- zone weather + time + wind + snow
    'client/visual.lua', -- timecycle/postFX/particles/fog/ambient sound
    'client/triggers.lua', -- client events + ticks driven by server directives
    'client/ambient.lua', -- NPC/traffic densities + dispatch + animals
    'client/spawnbeh.lua', -- behaviour of server NPC spawns (statebag)
    'client/access.lua', -- barrier + password keyboard + harvest + spawn points
    'client/hud.lua', -- restriction HUD bridge
    'client/nui.lua',
    'client/effects.lua',
    'examples/hooks_client.lua', -- DEMO integration hooks (Config.ExampleHooks)
}

server_scripts {
    'server/framework.lua', -- first: defines the Bridge global
    'server/zones.lua', -- ZoneStore (depends on framework)
    'server/tracking.lua', -- enter/exit + Combat state + ZTrack (ZoneStore + Bridge)
    'server/combat.lua', -- PvP weaponDamageEvent (Combat + Bridge)
    'server/weather.lua', -- weather 'everyone' mode (hooked to enter/exit)
    'server/triggers.lua', -- trigger decisions: conditions/cooldown/once/chain
    'server/groups.lua', -- group rules + territory/capture/income
    'server/access.lua', -- entry gates: ban/access/password/capacity/fees/schedule
    'server/economy.lua', -- harvest + robbery flag
    'server/spawns.lua', -- custom NPC spawns (OneSync + statebag)
    'server/admin.lua', -- command + actions + audit + broadcasts
    'examples/hooks_server.lua', -- DEMO integration hooks (Config.ExampleHooks)
}

ui_page 'web/dist/index.html'

files {
    'web/dist/index.html',
    'web/dist/assets/*',
}

dependencies {
    'aty_lib',
}

-- NOTE: escrow_ignore is generated at BUILD time from upload-config.json
-- (versions.escrow.escrowIgnore), so there is a single source of truth. Do not add
-- a block here: the build appends its own and two blocks would conflict.

escrow_ignore {
  'config.lua',
  'shared/locale.lua',
  'examples/*.lua'
}

dependency '/assetpacks'