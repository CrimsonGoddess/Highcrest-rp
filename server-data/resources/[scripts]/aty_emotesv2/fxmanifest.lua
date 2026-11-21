game 'gta5'
author 'atiysu'
lua54 'yes'
fx_version 'cerulean'

ui_page 'ui/index.html'

shared_scripts {
	'shared/locale.lua',
	'shared/config.lua',
}

client_scripts {
	'client/utils.lua',
	'client/*.lua',
}

server_scripts {
	'server/main.lua',
}

files {
	'ui/index.html',
	'ui/**/*',
}

escrow_ignore {
	"shared/*.lua",
	"client/open.lua",
	"server/open.lua",
	"stream/*.*",
}

exports {
	"PlayEmote",
	"SetPedExpression",
	"SetWalkingStyle",
	"CancelEmote"
}
dependency '/assetpacks'