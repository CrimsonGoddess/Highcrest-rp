# Troubleshooting

## `/zonemanager` does nothing / "no permission"

* A **"You do not have permission for Zone Creator"** notification means the command
  ran and the admin check failed — see the steps below.
* If you see **no** notification at all, make sure the resource is started and that
  `aty_lib` started before it. Turn on `Config.Debug` to see a
  `[zc-admin] /zonemanager denied` line in the server console for every refused attempt.

* Confirm you have access — see [Permissions & Roles](../getting-started/permissions.md).
  Quick test: `add_ace group.admin command.zonecreator allow`.
* Make sure `aty_lib` started **before** `aty_zonecreator` in `server.cfg`.

## Blips leak onto the minimap / radar

FiveM's area/radius blips can bleed onto the minimap (an engine limitation —
short-range doesn't work on them). If you see them there, set:

```lua
Config.MapAreaFill = false
```

Only the labelled **point** blip stays on the big map; the shape is still visible
up close via the in-world preview.

## Zone weather keeps snapping back / clock jumps to a fixed hour

Zone weather is re-asserted continuously while you are inside a zone, so it should
beat any weather script on its own. If it still misbehaves:

* Turn on `Config.Debug`. A repeating `[zc-weather] drift -> re-asserting …` line
  means another script is fighting the override — it is being corrected, but you
  should pause that script properly via `Config.WeatherSyncs`.
* If the **clock** sticks at one hour, the other script's time loop is still
  running (or its pause has the qb-style 18:00 side effect) — see
  [Weather Script Compatibility](weather-compatibility.md).
* If **rain is missing** on `RAIN` / `THUNDER`, another script is zeroing the rain
  level; same fix.

`qb-weathersync` is handled automatically. For everything else, see
[Weather Script Compatibility](weather-compatibility.md) for adapter templates and
a patch recipe.

## NPCs / traffic don't behave as configured

* **Ped Density 0 (or Empty Roads) but people/cars are still there** — the density
  settings only control what the engine spawns **next**; anything already streamed
  in stays. Zone Creator now actively despawns the leftovers, but only **ambient**
  population — mission/script peds (your own NPC spawns, other resources' peds,
  zone animals) are deliberately never deleted.
* **Ped Aggression = Hostile but nobody attacks** — ambient peds are wired to flee
  and to ignore events, so a relationship group alone does nothing. They are now
  given the full hostile treatment (no-flee, always-fight, unblocked events and an
  explicit combat task). Newly spawned peds are picked up within ~1.5 s.
* **Cops still respond after you die in a "no dispatch" zone** — respawning resets
  the dispatch services and the wanted cap to the game defaults; they are now
  re-applied automatically on spawn.
* **Scenario peds (sitting/working) ignore Ped Density** — scenario peds are a
  separate population and are now scaled together with Ped Density. Set
  **Scenario Peds** off to remove them entirely.

Remember that restrictions **stack** across overlapping zones: the most restrictive
value wins, while single-value settings (aggression, driving style) come from the
highest-**priority** zone.

## Ambient sound doesn't play

Ambient sound needs **`aty_3dsound`** started **and** a source URL for that sound
name in `Config.AmbientSounds`. Empty URLs are skipped silently (no audio ships
with the resource).

## The map is a blank dark grid

The remote map tiles are unreachable. Zones remain fully editable — this is only
the background tileset. Check outbound connectivity or use it as-is.

## Restriction (weapons/inventory/phone) not applying

* The relevant integration must be one of the [auto-detected scripts](../getting-started/dependencies.md).
  For a custom phone, wire `Config.Integrations.onPhoneLock`.
* Restrictions **stack** across overlapping zones (strictest wins) — check whether
  another zone is granting a bypass via **Bypass Groups**.

## A "no-entry" zone can still be entered

* Entry gates are per-zone: confirm the right gate is enabled (Group *No Entry*,
  Keycard, Password, Capacity, Toll/Rent).
* **Bypass Groups** and higher admin roles may be exempt by design.
* The player must actually be **detected inside** — very thin zones or extreme
  Min/Max Z limits can miss; widen them.

## Diagnostic mode

Set `Config.Debug = true` to print the decision/apply steps of each system to the
server console and F8. Turn it **off** in production.

## Still stuck?

Join the community: [https://discord.gg/dvPMYsRFNx](https://discord.gg/dvPMYsRFNx)
