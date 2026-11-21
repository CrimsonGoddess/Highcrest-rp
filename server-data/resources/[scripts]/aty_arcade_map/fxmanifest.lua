fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'aty_arcade_map'
author 'atiysu'
description 'The aty_arcade arcade hall\'s inside: the MLO (one room behind the storefront) with its furniture. The outside, terrace and parking lot are aty_arcade_map_site.'
version '1.0.0'

this_is_a_map 'yes'

-- stream/: the room's drawable, its ytyp with the MLO, the MLO instance's own ymap and _manifest.ymf (marks that ymap
-- INTERIOR_DATA: the game makes the interior proxy from it when a session starts). Built by tools/build_hall.py (`install room`),
-- which keeps the DLC_ITYP_REQUEST line below current. Restarting this resource while players are on needs them to reconnect
-- before going near the hall (a hot-loaded MLO has no interior proxy: the game crashes, GTA5_b3889.exe+93AFD7).
client_scripts {
    'client/*.lua',          -- dev builds: client/dev_scan.lua (site survey, arcade_cl_*); release zips leave it out (upload-config)
}

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_hall_room__2611062007.ytyp'


escrow_ignore {
  'fxmanifest.lua'
}

dependency '/assetpacks'