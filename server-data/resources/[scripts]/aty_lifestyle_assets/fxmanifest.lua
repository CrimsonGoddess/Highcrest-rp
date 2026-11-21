fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'aty_lifestyle_assets'
author 'atiysu'
description 'Streamed models and animations of aty_lifestyle. Started before it (dependency); a script update or restart of aty_lifestyle never reloads these files, so players in game are not affected.'
version '1.0.1'

-- everything in stream/ is streamed: table game props (aty_ty_*, aty_ch_*, aty_ck_*, aty_bj_shoe), court nets
-- (aty_ls_tennis_net, aty_ls_vb_net) and the custom clips (aty_ls_gym, aty_ls_volley, aty_ls_basketball)
data_file 'DLC_ITYP_REQUEST' 'stream/aty_tablegames.ytyp'


escrow_ignore {
  'fxmanifest.lua'
}

dependency '/assetpacks'