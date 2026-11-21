fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'aty_mechanic'
author 'atiysu'
description 'Cinematic tuning menu + mechanic job: live preview, quotes, persistent builds'
version '1.0.1'

dependency 'aty_lib' -- needs the build with RemoveMoney -> boolean, society money and stored vehicle props

shared_scripts {
    'config.lua',
    'config/locations.lua',
    'config/catalog.lua',
    'config/paints.lua',
    'config/packages.lua',
    'config/parts.lua',
    'shared/utils.lua',
    'shared/locations.lua',
    'shared/locale.lua',
    'shared/plates.lua',
    'shared/schema.lua',
    'shared/catalog.lua',
    'shared/parts.lua',
    'shared/ecu.lua',
}

client_scripts {
    'client/bridge.lua',
    'client/sounds.lua',
    'client/apply.lua',
    'client/nearby.lua',
    'client/catalog.lua',
    'client/camera.lua',
    'client/session.lua',
    'client/nui.lua',
    'client/quote.lua',
    'client/minigame.lua',
    'client/workshop.lua',
    'client/workorder.lua',
    'client/lift.lua',
    'client/admin.lua',
    'client/tow.lua',
    'client/towjobs.lua',
    'client/fieldrepair.lua',
    'client/obd.lua',
    'client/nitro.lua',
    'client/stance.lua',
    'client/drivemods.lua',
    'client/gearbox.lua',
    'client/plates.lua',
    'client/anpr.lua',
    'client/inspection.lua',
    'client/dyno.lua',
    'client/tablet.lua',
    'client/odometer.lua',
    'client/main.lua',
}

server_scripts {
    'server/config.lua',
    'server/bridge.lua',
    'server/db.lua',
    'server/security.lua',
    'server/access.lua',
    'server/locations.lua',
    'server/pricing.lua',
    'server/logs.lua',
    'server/economy.lua',
    'server/levels.lua',
    'server/invoices.lua',
    'server/persistence.lua',
    'server/sessions.lua',
    'server/transactions.lua',
    'server/stock.lua',
    'server/perms.lua',
    'server/supply.lua',
    'server/crafting.lua',
    'server/workorders.lua',
    'server/fieldrepair.lua',
    'server/obd.lua',
    'server/nitro.lua',
    'server/drivemods.lua',
    'server/tow.lua',
    'server/towjobs.lua',
    'server/tablet.lua',
    'server/management.lua',
    'server/quotes.lua',
    'server/requests.lua',
    'server/mileage.lua',
    'server/wear.lua',
    'server/vin.lua',
    'server/plates.lua',
    'server/anpr.lua',
    'server/inspection.lua',
    'server/main.lua',
    'server/open.lua',
    'server/selfcheck.lua',
}

ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/assets/*',
    'locales/*.json',
}

-- escrow_ignore is appended at package time from upload-config.json (single source).


escrow_ignore {
  'config.lua',
  'config/*.lua',
  'locales/*.json',
  'server/config.lua',
  'server/open.lua',
  'client/open.lua',
  'shared/schema.lua',
  'sql/*.sql'
}

dependency '/assetpacks'