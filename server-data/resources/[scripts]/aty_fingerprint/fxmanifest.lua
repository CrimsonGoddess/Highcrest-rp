fx_version 'cerulean'
game 'gta5'
author 'atiysu'
lua54 'yes'

ui_page 'web/dist/index.html'

shared_scripts{
  "shared/config.lua",
}

client_scripts {
  "client/client.lua",
}

server_script {
  "server/server.lua",
}

files {
	'web/dist/index.html',
	'web/dist/**/*',
}

escrow_ignore {
  "shared/*.lua",
  "items/*.lua",
}
dependency '/assetpacks'