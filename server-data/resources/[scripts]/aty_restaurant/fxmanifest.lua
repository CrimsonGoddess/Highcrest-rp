fx_version 'cerulean'
game 'gta5'

author 'ATY Scripts'
description 'Advanced Restaurant and Gastronomy Script'
version '2.1.0'

shared_scripts {
    '@aty_lib/shared.lua',
    '@ox_lib/init.lua',
    'shared/utils.lua',
    'shared/config.lua',
    'shared/config_items.lua',
    'shared/config_stations.lua',
    'shared/config_recipes.lua',
    'shared/locales.lua',
    'compat.lua',
    'rules.lua'
}

client_scripts {
    -- first: wraps CreateObject so every object this resource makes gets its interior room
    'client/interior_light.lua',
    'client/gizmo.lua',
    'client/builder.lua',
    'client/main.lua',
    'client/guide.lua',
    'client/open.lua',
    'client/admin_ext.lua',
    'client/cr3d/config.lua',
    'client/cr3d/util/*.lua',
    'client/cr3d/state.lua',
    'client/cr3d/render/*.lua',
    'client/cr3d/input/*.lua',
    'client/cr3d/focus/*.lua',
    'client/cr3d/replace/*.lua',
    'client/cr3d/main.lua',
    'client/biometrics.lua',
    'client/tenders.lua',
    'client/sabotage.lua',
    'client/delivery.lua',
    'client/npc.lua',
    'client/dui.lua',
    'client/tutorial.lua',
    'client/gfxphone.lua',
    'client/courier.lua',
    'client/pizza.lua',
    'client/seller_npc.lua',
    'client/microwave_prop.lua',
    'client/espresso_prop.lua',
    'client/consume_debug.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',      -- Init, LoadRestaurants, Grill Cooking, Task System
    'server/authz.lua',     -- Who may do what: admin, staff rank, permission matrix
    'server/held.lua',      -- Held food and checked item hand-overs
    'server/kitchen.lua',   -- Freezer, Prep Board, TakeItemToHand, AddCookItemFromHand
    'server/employees.lua', -- Health Inspector, Employees, Orders, PIN, Payment
    'server/dashboard.lua', -- Vue UI Callbacks: Menu, Stats, Settings, Supply
    'server/supply.lua',    -- Wholesale Orders, Delivery Vehicles, Delivery Missions
    'server/admin.lua',     -- Admin Menu, Restaurant/Station CRUD, Dispenser System
    'server/microwave.lua', -- Prep Board Spoilage, Microwave System
    'server/open.lua',
    'server/biometrics.lua',
    'server/tenders.lua',
    'server/sabotage.lua',
    'server/npc.lua',
    'server/courier.lua',
    'server/espresso.lua',
    'server/pizza.lua',
    'server/seller_npc.lua',
}

ui_page 'web/dist/index.html'

files {
    'web/dist/*.html',
    'web/dist/assets/*',
    'web/dist/blips/*',
    'web/dist/*.webp',
    'web/dist/*.png',
    'web/dist/*.svg',
    'web/dist/*.ico'
}

dependencies {
    'aty_lib',
    'aty_restaurant_assets'
}

-- NOTE: escrow_ignore is generated at package time from upload-config.json
-- (versions.escrow.escrowIgnore). Do not hardcode it here — a second block would be
-- merged with the generated one and could silently leave protected files readable.

escrow_ignore {
  'shared/*.lua',
  'data/*.sql',
  'items/*',
  'client/open.lua',
  'server/open.lua'
}

dependency '/assetpacks'