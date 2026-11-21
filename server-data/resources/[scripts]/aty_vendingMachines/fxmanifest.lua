fx_version 'cerulean'
game 'gta5'
author 'atiysu'
lua54 'yes'

shared_scripts{
    'config.lua'
}

client_scripts {
    'client/utils.lua',
    'client/main.lua',
    'client/preview.lua',
}

server_scripts {
    'server/utils.lua',
    'server/main.lua',
}

ui_page 'ui/index.html'

files {
    'ui/**/*.*',
    'deliveries.json',
    'database.json'
}

escrow_ignore{
    'config.lua',
}
dependency '/assetpacks'
dependency '/assetpacks'