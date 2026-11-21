fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'aty_arcade_assets'
author 'atiysu'
description 'Custom streamed models of aty_arcade (whack-a-mole cabinet and mole, later skee-ball, coin pusher...). Optional: aty_arcade draws stand-ins while these are missing and switches to them by itself once they stream. Start it before aty_arcade.'
version '1.0.0'

-- Everything in stream/ is streamed. Every archetype name starts with `aty_arcade_` (no clash with maps or other props).
-- The models are GENERATED: aty_arcade/tools/props/build_*.py (Blender + Sollumz, headless) writes the build-tagged .ydr / .ytyp
-- here and rewrites the data_file line below; aty_arcade/shared/config_props.lua maps the stable names to the tags.

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_mole__2611061249.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_gacha__2611061243.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_kiosk__2611061244.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_punch__2611061245.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_chaser__2611061242.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_wheel__2611071805.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_react__2611061247.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_kicker__2611061244.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_arm__2611101014.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_roller__2611061247.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_pusher__2611061246.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_dance__2611061243.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_splash__2611061248.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_stall__2611061249.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/aty_arcade_photobooth__2611061506.ytyp'


escrow_ignore {
  'fxmanifest.lua',
  'README.md'
}

dependency '/assetpacks'