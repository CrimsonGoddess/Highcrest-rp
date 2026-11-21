fx_version 'cerulean'
game 'gta5'
author 'atiysu'
lua54 'yes'

version '2.0.8'

ui_page 'ui/index.html'

shared_scripts{
  "shared/locale.lua",
  "shared/config.lua",
}

client_scripts {
  "client/utils.lua",
  "client/client.lua",
  "client/nui.lua",
}
server_scripts {
  "server/server.lua",
  "server/admin.lua",
}

files {
	'ui/index.html',
	'ui/**/*',
  'shared/catalog.json'
}

escrow_ignore {
  "shared/*.lua",
}

exports {
  'openDealership',
  'openInstallments',
  'getShops',
  'getShopData',
  'getPlayerInstallments',
  'getInstallmentById',
  'getDealershipVehicles'
}

dependencies {
  "aty_lib"
}

dependency '/assetpacks'