fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'aty_billing'
author 'Atiysu'
version '1.0.1'
description 'Modern billing / invoicing for ESX and QBCore, built on aty_lib'

ui_page 'web/dist/index.html'

shared_scripts {
    'shared/config.lua',
    'locales/*.lua',
}

client_scripts {
    'client/bridge.lua',
    'client/main.lua',
    'client/nui.lua',
    'client/target.lua',
    'client/license.lua',
    'client/forgery.lua',
    'client/tablet.lua',
}

server_scripts {
    'server/bridge.lua',
    'server/db.lua',
    'server/logs.lua',
    'server/validation.lua',
    'server/invoices.lua',
    'server/api.lua',
    'server/phone.lua',
    'server/recurring.lua',
    'server/enforcement.lua',
    'server/callbacks.lua',
    'server/license.lua',
    'server/suspensions.lua',
    'server/forgery.lua',
    'server/admin.lua',
    'server/scheduler.lua',
}

files {
    'web/dist/index.html',
    'web/dist/assets/*',
}

dependency 'aty_lib'


escrow_ignore {
  'fxmanifest.lua',
  'shared/config.lua',
  'locales/*.lua',
  'client/bridge.lua',
  'server/bridge.lua',
  'billing.sql',
  '*.md'
}

dependency '/assetpacks'