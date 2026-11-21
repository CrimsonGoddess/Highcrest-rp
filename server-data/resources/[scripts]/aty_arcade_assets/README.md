# aty_arcade_assets

Custom models for **aty_arcade**. Optional: without this resource aty_arcade still runs. Machine types that need a custom model
either draw a **stand-in** (whack-a-mole: `prop_table_06` with the claw plushes as moles) or stay off (Phase 4 types).

## Load order

```
ensure aty_arcade_assets
ensure aty_arcade
```

aty_arcade checks `GetResourceState('aty_arcade_assets') == 'started'` and, on every client, `IsModelInCdimage(model)`: a model that
streams is used, a missing one falls back to the stand-in. Nothing else needs to change.

## Models (generated)

`aty_arcade/tools/props/build_whackamole.py` builds them (Blender 5.1 + Sollumz, headless) and installs them here with build-tagged
names (`aty_arcade_mole_cab_01__<yymmddHHMM>`); `aty_arcade/shared/config_props.lua` maps the stable names to the tags and the
`data_file` line below in `fxmanifest.lua` is rewritten on every build. A connected client keeps an old model cached under the same
name, which is why every build gets a new one.

```
"C:/Program Files/Blender Foundation/Blender 5.1/blender.exe" --background --python tools/props/build_whackamole.py -- <out_dir>
"C:/Program Files/Blender Foundation/Blender 5.1/blender.exe" --background --python tools/props/render.py -- tools/props/build_whackamole.py <out_dir>
```

(run from `aty_arcade/`; `PROPKIT_DRY=1` builds without installing; `render.py` writes front / back / close PNG previews.)

| Archetype | What | Measures (the game's `Config.WhackAMole.Layouts.custom` matches them) |
|---|---|---|
| `aty_arcade_mole_cab_01` | whack-a-mole cabinet | 0.92 W x 0.88 D x 2.17 m, pivot on the floor, the player on **-Y**. Two side panels cut from one rounded profile with yellow T-moulding and side art; the playfield sunk between them, top z 0.86, six holes (x -0.27 / 0 / 0.27, y 0.10 / -0.17) in dirt mounds with rubber lips and a dark floor at z 0.80; padded bumper; forward-leaning apron with the MOLE BASH logo, coin door, ticket mouth; curved tower with a SCORE / BEST display, speakers, LED strips; forward-leaning lit marquee; charcoal back; four feet. All text in English. Collision: body (guards) to 0.92, tower, marquee. |
| `aty_arcade_mole_01` | the mole | 0.14 x 0.15 x 0.29, pivot in its middle, faces -Y; hidden at centre z 0.64, up at 0.915. No collision. |
| `aty_arcade_mole_mallet_01` | the soft mallet | pivot at the grip's end, shaft along +Z, the head's centre at 0.34, its flat faces in the swing plane. No collision. |

Proportions follow the professional mole-whacking redemption cabinets (manufacturer sheets: ~0.81 W x 0.71 D x 2.14 m H for the
tall model; waist-high playfield, padded front, tower with the score displays, backlit marquee); the design itself is our own, no
brand marks.

`tools/props/build_gacha.py` (set `aty_arcade_gacha`) and `tools/props/build_kiosk.py` (set `aty_arcade_kiosk`) build the next ones the
same way. Lit parts use `emissive.sps` (they glow at night), the capsule display `glass_spec.sps` with a DXT5 (alpha) texture.

| Archetype | What | Measures (the game's config matches them) |
|---|---|---|
| `aty_arcade_gacha_01` | giant capsule machine (stand-in `prop_gumball_03`) | 0.66 W x 0.60 D x 2.00 m, pivot on the floor, the player on **-Y**. White rounded cabinet on a black plinth, side art; the front panel with the prize outlet (smoked flap, chrome frame, a tray: floor z 0.58 out to y -0.375), the turn handle at z 1.00 (grip out to y -0.38), the token plate, the rarity legend, the CAPSULE POP logo; a glass display (z 1.18 - 1.68) full of two-tone capsules in front of a lit backdrop; a lit marquee and a giant capsule dome ringed with bulbs. Collision: cabinet, display, header. `Config.Gacha.Machines.aty_arcade_gacha_01`. |
| `aty_arcade_capsule_01` / `_02` / `_03` | the capsule it hands out: common (blue), rare (purple), epic (gold) | a sphere of r 0.04 over a white half with a rim band, pivot in its middle. No collision. Stand-ins: pool balls (`Config.Gacha.CapsuleStandIn`, `Config.Hands.capsule_*.standIn`). |
| `aty_arcade_kiosk_01` | token kiosk (stand-in `prop_arcade_02`) | 0.52 W x 0.50 D x 1.84 m, the player on **-Y**. Navy body with side art, a touchscreen leaning back ~7 degrees (lit BUY TOKENS menu), a payment nose (bill acceptor, card reader) at z 0.90 - 1.04, the token cup at z 0.56 - 0.72 with an amber light and tokens in it, front art, a lit TOKENS sign on top. Collision: lower body, nose + screen, sign. |

Built after the giant capsule machines of arcades and party rentals (~0.80 x 0.80 x 1.75 - 1.90 m: a large turn handle, ~100 mm
capsules, an oversized clear display, a prize compartment) and the floor token / change machines (~0.46 W x 0.47 D x 1.67 m: a 21"
touchscreen, a bill acceptor, a card reader, a token cup, a TOKENS header); our own designs, no brand marks.

Later (Phase 4, off until they exist): `aty_arcade_skee_01`, `aty_arcade_pusher_01`, `aty_arcade_pinball_01`, `aty_arcade_photobooth_01`.

## Making them (Blender + Sollumz)

1. Model at real scale (1 unit = 1 m), the player side facing -Y.
2. Export with Sollumz: `.ydr` (drawable), `.ytd` (textures, under 16 MB), `.ybn` (collision; the mole needs none, the cabinet a
   simple box with the top at the hole height), and one `.ytyp` for all archetypes. Dynamic props: archetype flag `Dynamic`.
3. Put the files in `stream/`, uncomment the `data_file 'DLC_ITYP_REQUEST'` line in `fxmanifest.lua`.
4. Restart this resource, then aty_arcade (a player already in game may need to reconnect for new stream files).

Every archetype name starts with `aty_arcade_`. No ymap, no map change.
