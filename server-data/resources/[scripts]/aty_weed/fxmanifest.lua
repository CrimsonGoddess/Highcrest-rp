fx_version 'cerulean'
game 'gta5'
author 'atiysu'
lua54 'yes'

games {
  "gta5",
  "rdr3"
}

ui_page 'ui/index.html'

shared_scripts{
  "shared/locale.lua",
  "shared/*.lua",
}

client_scripts {
  '@PolyZone/client.lua',
  "client/client.lua",
  "client/equipment.lua",
  "client/actions.lua",
  "client/cornerselling.lua",
  "client/crafting.lua",
  "client/drugrun.lua",
  "client/events.lua",
  "client/nui.lua",
  "client/planting.lua",
  "client/racks.lua",
  "client/shop.lua",
  "client/using.lua",
}

server_script {
  "server/main.lua",
  "server/bagging.lua",
  "server/buckets.lua",
  "server/callbacks.lua",
  "server/events.lua",
  "server/rolling.lua",
  "server/selling.lua",
  "server/racks.lua",
  "server/equipment.lua",
}

files {
	'ui/index.html',
	'ui/**/*',
}

escrow_ignore {
  'shared/*.lua',
}

dependencies {
    'PolyZone',
    'aty_lib'
}
dependency '/assetpacks'
dependency '/assetpacks-redm'