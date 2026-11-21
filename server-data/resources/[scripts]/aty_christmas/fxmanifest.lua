fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'atiysu'
description 'ATY Christmas - Santa Claus, flying sleigh, gift drops and the gift hunt'
version '1.0.1'

dependencies {
    'aty_lib',
}

shared_scripts {
    'config.lua',
    'locales.lua',
}

client_scripts {
    'client/bridge.lua',
    'client/debug.lua',
    'client/nui.lua',
    'client/appearance.lua',
    'client/santa.lua',
    'client/sleigh.lua',
    'client/gifts.lua',
    'client/hunt.lua',
    'client/main.lua',
}

server_scripts {
    'server/bridge.lua',
    'server/rewards.lua',
    'server/santa.lua',
    'server/gifts.lua',
    'server/hunt.lua',
    'server/admin.lua',
    'server/main.lua',
}

ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/assets/*',
    'ui/sounds/*',
    'stream/aty_christmas.ytyp',
    'data/peds.meta',
}

-- custom sleigh prop (aty_xmas_sleigh.ydr is streamed from stream/)
data_file 'DLC_ITYP_REQUEST' 'stream/aty_christmas.ytyp'
-- Santa Claus add-on ped (stream/santa/santaclaus.*)
data_file 'PED_METADATA_FILE' 'data/peds.meta'

-- escrow_ignore is appended at package time from upload-config.json.


escrow_ignore {
  'config.lua',
  'locales.lua',
  'client/appearance.lua',
  'fxmanifest.lua',
  'client/bridge.lua',
  'server/bridge.lua',
  'docs/*.md',
  '*.md'
}

dependency '/assetpacks'