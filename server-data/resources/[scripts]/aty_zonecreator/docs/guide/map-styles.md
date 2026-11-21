# Map Styles

The background map in the admin panel can use more than one tile set. Two ship ready to
use: the default **Atlas** and a **Satellite** map. When two or more styles are configured, a
small **style picker** appears under the map controls. Each admin's choice is
remembered in their own game client.

Zones are stored in GTA world coordinates, so **switching the style never moves a
zone** — only the background picture changes.

## Configure styles

In `config.lua`:

```lua
Config.MapStyle = 'atlas'      -- default style id
Config.MapStyles = {
    { id = 'atlas', label = 'Atlas',
      url = 'https://raw.githubusercontent.com/atiysuu/mapStyles/main/styleAtlas/{z}/{x}/{y}.jpg' },
    { id = 'satellite', label = 'Satellite',
      url = 'https://raw.githubusercontent.com/atiysuu/mapStyles/main/satellite/{z}/{x}/{y}.jpg',
      maxNativeZoom = 5 },
}
```

| Field | Description |
| --- | --- |
| `id` | Unique, letters/numbers/`_`/`-`, up to 24 characters. |
| `label` | Name shown on the picker (up to 24 characters). |
| `url` | Tile template containing `{z}`, `{x}` and `{y}`. Must start with `https://`, `http://` or `nui://`. An entry with an empty `url` is hidden. |
| `maxNativeZoom` | Deepest zoom level your tile set has (default `5`, allowed 3–8). Deeper zoom is scaled up from it. |

Up to 8 styles are used. Invalid entries are skipped, and if nothing usable is left
the panel keeps the default Atlas.

## Tile requirements

{% hint style="warning" %}
Your tiles **must use the same grid as the default Atlas**: 256 px tiles, zoom 5 =
8192 × 8192 px covering the whole map, `x`/`y` starting at 0 in the top-left. A set cut
on a different grid will still display, but it will sit in the wrong place relative to
your zones.
{% endhint %}

**Check alignment before using a set.** Open the panel, switch to the new style and
compare a few landmarks with the Atlas (Legion Square, the airport runway, Fort
Zancudo). Draw a small circle on a landmark in Atlas, switch style, and confirm it is
still on the same landmark.

## Hosting your own tiles

* **Web host / CDN** — any `https://` host that serves `{z}/{x}/{y}` files.
* **Inside this resource** — put the tiles in the resource, list them under `files {}`
  in `fxmanifest.lua`, and use `nui://aty_zonecreator/your-folder/{z}/{x}/{y}.jpg`.

## Satellite set: source and attribution

The built-in satellite style is hosted in the `atiysuu/mapStyles` repository. It is derived
from the satellite layer of [CreepPork/GTAV-Maps](https://github.com/CreepPork/GTAV-Maps)
(MIT License, Copyright (c) 2019 Ralfs Garkaklis), re-projected onto the Atlas grid and re-cut
into zoom 0–5 tiles. The original license text is kept with the tiles.

{% hint style="warning" %}
The imagery is a rendering of the GTA V map. Grand Theft Auto V and its artwork belong to
Rockstar Games / Take-Two Interactive. The MIT license covers CreepPork's work, not
Rockstar's rights, and this is an unofficial fan-made derivative. If you prefer not to use it,
remove the `satellite` entry (or point its `url` at tiles you are licensed to use).
{% endhint %}

**Accuracy.** Atlas and Satellite are two different drawings of the same map, so they do not
agree perfectly. Zones always keep their world coordinates and sit in the same place in both
styles, but a feature can appear a few pixels apart between the two (typically 1–2 px, up to
about 6 px in places such as around LSIA). One pixel at the deepest native zoom is about 1.5
world units.
