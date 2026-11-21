fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'aty_lifestyle'
author 'atiysu'
description 'Social Life & Wellness Pack: body stats with real effects, gym, street sports, bar games with wagers, busking, painting, coaching, tournaments'
version '1.0.2'

dependencies {
    'aty_lib',
    'aty_lifestyle_assets',   -- streamed models + clips (a separate resource: restarting this one never reloads them)
}

shared_scripts {
    'config.lua',
    'config/progress.lua',
    'config/stations.lua',
    'config/exercises.lua',
    'config/games.lua',
    'config/tablegames.lua',
    'config/tablegames_chess.lua',
    'config/tablegames_checkers.lua',
    'config/tablegames_batak.lua',
    'config/tablegames_pisti.lua',
    'config/tablegames_blackjack.lua',
    'config/hobbies.lua',
    'config/social.lua',
    'config/venues.lua',
    'config/routes.lua',
    'config/records.lua',
    'config/achievements.lua',
    'config/items.lua',
    'shared/utils.lua',
    'shared/locale.lua',
    'shared/defs.lua',
}

client_scripts {
    'client/bridge.lua',
    'client/util.lua',
    'client/lib/dataview.lua',   -- float matrix buffer for the pose gizmo (DRAW_GIZMO), from aty_mapeditor
    'client/nui.lua',
    'client/props.lua',
    'client/profile.lua',
    'client/effects.lua',
    'client/stations.lua',
    'client/engine.lua',
    'client/fitness.lua',
    'client/app.lua',
    'client/matches.lua',
    'client/armwrestle.lua',
    'client/streetball.lua',
    'client/boxing.lua',
    'client/rally.lua',
    'client/tablegames.lua',
    'client/lastcard.lua',
    'client/tycoon.lua',
    'client/boardgames.lua',
    'client/cardgames.lua',
    'client/routes.lua',
    'client/busking.lua',
    'client/painting.lua',
    'client/coaching.lua',
    'client/demo.lua',
    'client/social.lua',
    'client/admin.lua',
    'client/main.lua',
}

server_scripts {
    'server/config.lua',
    'server/open.lua',
    'server/bridge.lua',
    'server/db.lua',
    'server/security.lua',
    'server/ledger.lua',
    'server/profiles.lua',
    'server/engine.lua',
    'server/stations.lua',
    'server/venues.lua',
    'server/records.lua',
    'server/achievements.lua',
    'server/sessions.lua',
    'server/fitness.lua',
    'server/items.lua',
    'server/escrow.lua',
    'server/matches.lua',
    'server/betting.lua',
    'server/armwrestle.lua',
    'server/streetball.lua',
    'server/boxing.lua',
    'server/rally.lua',
    'server/tablegames.lua',
    'server/lastcard.lua',
    'server/tycoon.lua',
    'server/chess.lua',
    'server/checkers.lua',
    'server/batak.lua',
    'server/pisti.lua',
    'server/blackjack.lua',
    'server/routes.lua',
    'server/busking.lua',
    'server/painting.lua',
    'server/coaching.lua',
    'server/demo.lua',
    'server/social.lua',
    'server/tournaments.lua',
    'server/app.lua',
    'server/admin.lua',
    'server/main.lua',
}

-- streamed props and clips live in aty_lifestyle_assets (built by anims/tablegames_props.py and anims/gen_*.mjs)

ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/assets/*',
    'locales/*.json',
    'locales/ui/*.json',
    'images/cards/*.png',      -- Last Card faces (runtime texture dictionary)
    'images/board/*.png',      -- LS Tycoon board + dice, chess / checkers boards
    'images/cards52/*.png',    -- Batak / Pişti / Blackjack cards
}

-- escrow_ignore is appended at package time from upload-config.json (single source).


escrow_ignore {
  'config.lua',
  'config/*.lua',
  'locales/*.json',
  'locales/ui/*.json',
  'server/config.lua',
  'server/open.lua',
  'sql/*.sql'
}

dependency '/assetpacks'