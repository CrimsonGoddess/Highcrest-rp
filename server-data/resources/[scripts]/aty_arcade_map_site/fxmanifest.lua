fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'aty_arcade_map_site'
author 'atiysu'
description 'The aty_arcade hall\'s outside: the building shell, the terrace, the parking lot, and the park around them (the park\'s own ground and collision with the lot cut out). It replaces the park\'s static collision and ymaps: restart it only while no player is near the park (a player standing on it crashed, GTA5_b3889.exe+559A59).'
version '1.0.0'

this_is_a_map 'yes'

-- stream/: the shell, terrace and lot drawables, their ytyp and ymap (tools in aty_arcade_map/tools/build_hall.py, `install`
-- keeps the DLC_ITYP_REQUEST line below current), and the game's park files with the lot taken out (hw1_26_park.ydr,
-- hw1_26_decal_park.ydr, hw1_26_0.ybn - aty_arcade_map/tools/park_replace.py).
client_scripts {
    'client/hide.lua',
    'client/dev_*.lua',       -- dev builds: client/dev_probe.lua (arcade_cl_probe); release zips leave it out (upload-config)
}

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_hall__2611062007.ytyp'


escrow_ignore {
  'fxmanifest.lua',
  'client/hide.lua'
}

dependency '/assetpacks'