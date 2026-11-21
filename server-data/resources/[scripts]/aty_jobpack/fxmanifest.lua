fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'atiysu'
description 'Job Pack'
version '1.1.11'

shared_scripts {
    -- Explicit order: config must load before locale (locale.lua reads Config.Locale).
    'shared/config.lua',
    'shared/levels.lua',
    'shared/achievements.lua',
    'shared/missions.lua',
    'shared/locale.lua',
}

client_scripts {
    '@ox_lib/init.lua',
    'client/target.lua',
    'client/main.lua',
    'client/nui.lua',
    'client/jobs/*.lua',
}

server_scripts {
    'server/sqlcheck.lua',
    'server/main.lua',
    'server/helpers.lua',
    'server/achievement.lua',
    'server/mission.lua',
    'server/lobby.lua',
    'server/trucks.lua',
}

files {
    'web/dist/**/*.*',
    'web/dist/*.*',
}

ui_page 'web/dist/index.html'

-- escrow_ignore is appended at package time from upload-config.json, because it
-- differs per version: the escrow build lists the files that stay readable, the
-- open build ignores everything. Keeping a second copy here put a duplicate
-- escrow_ignore block in both zips.

dependencies {
    'aty_lib',
    'tractor' -- Job Pack Assets in your portal.cfx.re
}

escrow_ignore {
  'shared/*.lua',
  'client/*.lua',
  'client/jobs/*.lua',
  'server/*.lua',
  'aty_jobpack.sql',
  'README.md'
}

dependency '/assetpacks'