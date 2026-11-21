fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'velthir_tatto'
author 'velthir'
description 'Velthir Ink - tattoo artist job, custom tattoo studio and server-side tattoo system'
version '1.0.0'

shared_scripts {
    'shared/config.lua',
    'shared/locale.lua',
    'locales/*.lua',
    'shared/util.lua',
    'shared/catalog.lua',
}

server_scripts {
    'server/sv_config.lua',
    'server/bridge.lua',
    'server/db.lua',
    'server/png.lua',
    'server/callback.lua',
    'server/log.lua',
    'server/ink.lua',
    'server/players.lua',
    'server/session.lua',
    'server/ownership.lua',
    'server/addons.lua',
    'server/orders.lua',
    'server/business.lua',
    'server/tool.lua',
    'server/thumbs.lua',
    'server/main.lua',
}

client_scripts {
    'client/bridge.lua',
    'client/ink.lua',
    'client/camera.lua',
    'client/appearance.lua',
    'client/tool.lua',
    'client/photos.lua',
    'client/studios.lua',
    'client/session.lua',
}

ui_page 'html/index.html'

files {
    'data/catalog.json',
    'data/velthir_ink_overlays.xml',
    'html/index.html',
    'html/style.css',
    'html/parlor.css',
    'html/studio.css',
    'html/img/*.svg',
    'html/sounds/*.ogg',
    'html/lang.js',
    'html/locales/*.js',
    'html/trace.js',
    'html/app.js',
    'html/kiosk.js',
    'html/buzz.js',
    'html/ui.js',
    'html/capture.js',
    'html/thumbs.json',
    'html/thumbs/*.webp',
    'html/editor.js',
    'html/ownink.js',
    'html/fonts/fonts.css',
    'html/fonts/**/*.woff2',
}

data_file 'PED_OVERLAY_FILE' 'data/velthir_ink_overlays.xml'

dependencies {
    'aty_lib',
    '/onesync',
}


escrow_ignore {
  'fxmanifest.lua',
  'shared/config.lua',
  'shared/locale.lua',
  'locales/*.lua',
  'server/sv_config.lua',
  'server/bridge.lua',
  'client/bridge.lua',
  'install/*',
  'sql/*',
  '*.md'
}

dependency '/assetpacks'