# Jukebox songs

Every song in this folder is dedicated to the public domain under **CC0 1.0 Universal**
(https://creativecommons.org/publicdomain/zero/1.0/): free to use, change and redistribute for any purpose, commercial
included, with no credit required. The artists are named here and in the jukebox anyway.

The files were converted for the jukebox (loudness matched to -16 LUFS, Opus 48 kbps in Ogg, metadata stripped).

| File | Title | Artist | Album | Source (license on the item page) |
|---|---|---|---|---|
| roller_fever.ogg | Roller Fever | Loyalty Freak Music | ROLLER DISCO DANCE DANCE | https://archive.org/details/LoyaltyFreakMusic-ROLLERDISCODANCEDANCE |
| cant_stop_my_feet.ogg | Can't Stop My Feet ! | Loyalty Freak Music | ROLLER DISCO DANCE DANCE | https://archive.org/details/LoyaltyFreakMusic-ROLLERDISCODANCEDANCE |
| beat_explosion.ogg | High Technologic Beat Explosion | Loyalty Freak Music | ROBOT DANCE ! | https://archive.org/details/ROBOTDANCE |
| so_alive.ogg | Everyone is so alive | Loyalty Freak Music | ROBOT DANCE ! | https://archive.org/details/ROBOTDANCE |
| go_to_the_picnic.ogg | Go to the Picnic | Loyalty Freak Music | POSITIVE ATTITUDE ! | https://archive.org/details/LoyaltyFreakMusicPOSITIVEATTITUDE20170920175908839 |
| street_of_love.ogg | Street of love | Loyalty Freak Music | POSITIVE ATTITUDE ! | https://archive.org/details/LoyaltyFreakMusicPOSITIVEATTITUDE20170920175908839 |
| everything_is_groovy.ogg | Everything is groovy (How to move your body) | Komiku | Helice Awesome Dance Adventure !! | https://archive.org/details/Komiku-HeliceAwesomeDanceAdventure |
| punk_rock_circuit.ogg | Punk Rock Circuit | Komiku | Komiku Incredible Kart Game | https://archive.org/details/komiku-incredible-kart-game |
| sunglasses.ogg | Sunglasses | Loyalty Freak Music | INSTRUMENTAL R&B BEATS TO SING OR RAP ON | https://archive.org/details/LoyaltyFreakMusic-INSTRUMENTALRBBEATSTOSINGORRAPON |
| dancing_in_the_street.ogg | Lack of Color - Dancing in the street | Loyalty Freak Music (as Lack of Color) | LOFI AMBIENT SONGS ! | https://archive.org/details/loyalty-freak-music-lofi-ambient-songs |

Adding your own: put an .ogg / .mp3 / .wav here and add a line to `Config.Jukebox.Songs` (shared/config_games.lua) with its length
in seconds (`sec`). Use only music you have the right to redistribute. Small files keep the resource download small for players:
`ffmpeg -i in.mp3 -af loudnorm=I=-16:TP=-1.5 -c:a libopus -b:a 48k out.ogg`.
