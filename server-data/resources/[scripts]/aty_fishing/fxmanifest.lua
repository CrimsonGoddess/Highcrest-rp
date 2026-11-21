fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Aty Scripts'
description 'Aty Scripts Fishing'
version '1.4.1'

shared_scripts {
    'shared/config.lua',
    'shared/locales/*.lua',
    'shared/locale.lua',
    'shared/theme.lua',
    'shared/items.lua',
    'shared/tasks.lua',
    'shared/missions.lua',
}

client_scripts {
    '@PolyZone/client.lua',
    '@PolyZone/CircleZone.lua',
    'client/fishing.lua',
    'client/main.lua',
    'client/nui.lua',
    'client/commands.lua',
    'client/zone.lua',
    'client/diving.lua',
    'client/treasure.lua'
}

server_scripts {
    'server/main.lua',
    'server/license.lua',
    'server/diving.lua',
    'server/treasure.lua',
}

files {
    'web/dist/**/*',
    'web/dist/*',
    'shared/zones.json'
}

ui_page 'web/dist/index.html'

-- escrow_ignore is appended at package time from upload-config.json, because it
-- differs per version: the escrow build lists the files that stay readable, the
-- open build ignores everything. Keeping a second copy here put a duplicate
-- escrow_ignore block in both zips.

escrow_ignore {
  'shared/*.lua',
  'shared/locales/*.lua',
  'client/*.lua',
  'server/*.lua',
  'items/*',
  'data.sql',
  'README.md'
}

dependency '/assetpacks'