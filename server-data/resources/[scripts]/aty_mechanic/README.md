# aty_mechanic

Cinematic tuning menu and mechanic job on aty_lib.

## Parts workflow (mechanics)

A quote the customer pays no longer goes onto the car at once. The money is held by a **work order**
and the mechanic installs every line by hand:

1. **Parts shelf** (`shelf` on the location): take the parts from the shop stock into your inventory.
2. **The car**: every line has a point (hood, wheel, rear, side, window, cabin). Use the target
   "Install", the character walks to the point and plays the animation, then a minigame runs
   (bolt ring / key sequence / pressure). A failed minigame keeps the part; try again.
3. Each finished install is saved at once. When every line is in, the order is paid out
   (commission to the mechanic, the rest to the society). Lines still missing after
   `Config.WorkOrders.ttlMinutes` are refunded to the customer.

Crew (`Config.WorkOrders.team`): other mechanics of the shop target the car ("Join the work order")
and work the same list at the same time, up to `max` of them. A line is taken by one mechanic at a
time (the HUD shows who is on it), and each mechanic gets the commission and XP of the lines they
installed. The lead (who sent the quote) can take a member off; a member can leave.

Stock comes from:

- **Depot** (`shelf`, one panel with two tabs): take / put parts, and order parts with the society's
  money (also from the tablet). A van parks at `delivery` after `Config.Supply.leadSeconds`; carry
  the boxes (target on the van, markers show the way) to the shelf. `terminal` opens the same panel.
- **Crafting bench** (`bench`): `Config.Crafting.recipes`, materials from the inventory, the part
  goes into the shop stock.
- Admins: `/mechanic_stock <shopId> [item n]`, exports `AddStock(shopId, item, n)`, `GetStock`.

The NPC mechanic (self-service) installs with a short animation (`Config.SelfService.installMs`).
`Config.WorkOrders.enabled = false` restores instant installs after payment.

## Menu

The menu opens on a home screen: every part of the workshop at once as cells (each group of
`Config.Sections` — Paint, Wheels & tyres, Body, Lights, Interior, Plates, Other — and each tab
without groups — Performance, Pro builds), in `Config.Home.order`. Each cell names what is inside
(parts flagged `isNew` first, with a New label) and badges how many of its parts are being changed;
above them the car's condition (engine, body and tyre meters; a click opens the repair page). A
cell opens its parts; Back / Esc / right click goes up again, Q / E jump to the previous / next cell. The search (T, or the box on the home screen) finds a part by its name, its search words
(`kw_<category>` in the locales: "turbo", "cam filmi", "underglow"…) or an option's own name (a wing,
a rim), and opens it; before anything is typed it lists `Config.Home.popular`. The mouse works
everything: hover picks, a click opens or takes, the wheel scrolls; the selected option shows what a
click does ("Add to cart · $1,050", "Hold · Buy …"); a held buy fills the selection bar, and the
button answers in place ("✓ Added", "✓ Installed") while the part flies into the cart, which
bumps and rolls its total (`cart_add` / `quote_sent` in `Config.Sounds`). Every choice previews live on the car; the
camera frames the part (`Config.Camera`). Mechanics fill a cart (the bar under the list sends the
quote) and send a quote (also to themselves, with the staff discount `Config.Quotes.selfQuote`);
self-service buys from the NPC.

- Customer orders (`Config.Requests`): at a bay, a player who is not a mechanic opens the same menu,
  picks parts with the live preview and sends the cart as an order (nothing is paid). The mechanics
  on duty get a notice and see it on the tablet (Quotes → Customer orders); the mechanic who opens
  that car gets the cart filled in and the customer picked, adds anything else, and sends the quote
  as usual. With nobody on duty the bay points the customer to the NPC. Orders live in memory for
  `ttlMinutes`. A customer's menu is only the cart (no other card pages, no dyno).
- From the tablet (`Config.Requests.offer`): open an order, send the quote at the suggested price or
  at your own (`minPct`..`maxPct` of it) without opening the car. The customer approves and pays on
  their screen wherever they are (`anywhere`); the car, still in its bay, then gets the work order.
- Dyno (`Config.Dyno`, Performance page of the vehicle card, key `V`): a pull with power and torque
  curves for the car as it is and with the previewed changes. The peak comes from the game's drive
  force of the car with its mods, its top speed and mass, times this resource's own power effects;
  `scale` tunes the numbers. The sheet lists peak power and torque with their rpm, power to weight,
  top speed, drivetrain, gearbox, weight and induction, each with the gain over the car as it is;
  the graph marks the peaks and the power band (90 % of the peak or more), and a hover reads both
  runs at any rpm. A run starts with two throttle blips (`leadMs`, start lights, GO), the shift
  lights climb with the pull, each peak chimes, and at the end the gains count up to a reward or a
  loss sound (`dyno_*` in `Config.Sounds`). The menu and the card step aside while it is open.
  Display only.

- Paint: 69 colours in 9 families, custom colour for primary / secondary, pearl, wheel, interior
  and dashboard colour. Chameleon paints need a streamed paint pack (`Config.Chameleon`, off).
- Lights (xenon, neon + colour, tyre smoke), livery, roof livery, plate style, horn, extras.
- Wheels & tyres: custom / drift tyres, rim fit (width / size %), stance (camber, track, lowering,
  set by 0.1° / 1 mm in a slider panel).
- Performance: engine, brakes, gearbox, suspension, armour, turbo, air intake, nitro, engine sound,
  anti-lag, driving profile (grip / drift).
- Vehicle card: stats, condition (engine / body / tyres repaired one by one or all at once, wear and
  service), record (cart / receipt, service history of the car).

## Repairs, wear and field kits

- Repairs per part, priced by the server from the car's health (`Config.Repair`). In a work order each
  repaired part needs its part (`Config.Repair.items`).
- Repairs include glass: the broken windows of the car (the ones its model has) are their own repair
  line (`Config.Repair.glassPerWindow`, Window Glass in a work order).
- Wear (`Config.Wear`): oil, spark plugs, coolant, battery, brake pads, clutch and tyres wear with the
  distance driven since their last service. Past `warnAt` the driver feels it: less power, misfires
  (power cuts with a pop), overheating (less power and engine damage, then a stall until it cools),
  a battery that needs a few tries to start, weaker brakes, slower gear changes, less grip. Overdue
  oil wears the engine with every km. Service from the condition page (NPC, or a mechanic's work
  order line with the part). Parts are rows per (plate, part): add your own in `Config.Wear.parts`
  and `order`.
- Salvage (`Config.Salvage`): a part that comes off in a work order gives the mechanic materials.
- Field kits (`Config.FieldRepair`): Repair Kit (engine up to `engineTo` %) and Tyre Repair Kit, used
  by a mechanic next to any car.
- OBD scanner (`Config.Obd`, item `mech_obd`, anyone unless `mechanicOnly`): used next to a car or
  inside it, it reads a report built on the server: condition, fault codes (P0300 misfire, P0217
  overheating, P0521 oil pressure, P0700 clutch, C0750 tyre pressure, worn pads / tyres), wear and
  the next service, performance parts, nitro and the car's service book (its invoices, without
  names). `exports.aty_mechanic:GetVehicleReport(netIdOrEntity)` returns the same report.
- Inspection report (`Config.Inspection`, item `inspection_report`): a mechanic's OBD scan of a
  registered car has "Print inspection report". The report (odometer and the ECU's distance,
  condition, findings, services, ECU map stress, VIN, the workshop and the inspector) is kept on the
  server; the item only points at it. Its holder reads it from the inventory and can show it to the
  player next to them (a buyer); a newer report of the same car is pointed out.
- Odometer tampering (`Config.Odometer`, item `odometer_tool`): in the driver's seat the tool writes
  a lower reading to the dash (12 s, car standing still). The ECU keeps the real distance: a
  mechanic's OBD scan shows "Odometer mismatch" and the inspection report is stamped "Odometer wound
  back". `GetMileage` is the dash, `GetRealMileage` the ECU. The distance is kept for cars the
  workshop has a record of (a build row).

## Driving parts

- Nitro (`Config.Nitro`): hold the key (default Left Shift); the fill level is kept per plate on the
  server; a Nitro Bottle used next to the car refills it.
- Air intake (`Config.Intake`), engine sound (`Config.EngineSounds`), anti-lag (`Config.AntiLag`),
  driving profiles (`Config.HandlingProfiles`).
- Launch control (`Config.LaunchControl`): standing still, brake + throttle hold the revs; letting go
  of the brake launches with extra torque for a moment.
- ECU map (`Config.Ecu`, Performance → ECU Map): boost, ignition timing and fuel mixture on sliders,
  the menu shows the power gained and the engine stress. Stress wears oil, plugs, coolant and clutch
  faster; past `knockAt` the engine knocks at full load (power cut, engine damage, OBD P0325), past
  `blowAt` a knock with a hot engine can blow it. A rich mixture and less timing take stress off.
  The dyno shows the map's power.
- Air suspension (`Config.AirSuspension`): the driver steps the ride height (Page Up / Page Down,
  rebindable); every client sees it, the bags move smoothly.
- Engine power, handling, stance and engine sound are applied on the clients (FiveM has no server
  side for them); the money and every fill level stay on the server.

## Lift and jack

`Config.Lift` / `Config.Jack`: a bay with `lift = true` gets a two-post lift. The mechanic of the car's
open work order raises / lowers it from the bay's target; lines of `Config.Lift.required` (gearbox,
exhaust, suspension) need the car up there. Wheel lines with the car down put a jack under it.
A closed work order puts a raised car back down.

## Towing

`Config.Tow`. Each workshop has a garage point (`garage` / `garageSpawn` in config/locations.lua, also
placeable with the editor) where mechanics take out a flatbed or a hook truck for a deposit and return it.

- Flatbed: target the truck to lower the ramp, hook the winch to the car behind, winch it up the
  ramp onto the bed (the car follows the slope; the rope and straps show for everyone), strap it
  down, and the same way back off. The truck will not drive with the ramp down.
- Hook trucks (`towtruck`, `towtruck2`): hook / release the car behind with the game's own tow hook.
- Cones and barriers from the job truck.
- Calls: players type `/calltow [note]` (`/calltow cancel` cancels). Mechanics on duty see them on the
  tablet (Tow page), take one (route on the map) and mark it done: the caller pays base + distance,
  the mechanic gets the commission, the workshop the rest.
- NPC jobs (tablet → Tow → NPC job): a broken-down car on a road somewhere in town with its driver
  waiting. Dead battery: jump start with your tow truck next to it. Flat tyre: Tyre Repair Kit.
  Engine failure / crash: bring it to the workshop. Wreck: to the scrapyard (`missions.scrapyard`),
  you keep the scrap. The server checks each step and pays.
- Impound: a towed car let go at an impound garage of aty_garage_v2 can be handed over there (police
  jobs in `impound.jobs` can impound any car). aty_garage_v2 exports `GetImpoundLots` and
  `ImpoundVehicle` for this.

## Underground workshop

`Config.Illegal`. `/mechanic_admin newillegal <id> [label]` makes a workshop with `illegal = true`: no
blip, served by its NPC only (place the NPC and a bay in the editor as usual), whoever is on duty.
It takes only `payItem` (dirty money as an inventory item; no bank or cash, and a legal shop never
takes it), adds `markup`, and writes nothing down (no invoice, so the car's service book stays
clean). Police jobs are turned away; `passItem` (when set) is needed. Only there: the race nitro
(nitro stage 3) and the unlocked ECU (the ECU map's power gain and stress x its `fx`). A mechanic's
OBD scan and the inspection report list them as illegal.

## Workshop editor (admins)

`/mechanic_admin` edits the nearest workshop in game (`/mechanic_admin <id>`, `/mechanic_admin new <id>
[label]`): walk to a spot and press E to put the selected point there (centre, NPC, shelf, terminal,
bench, van parking, bays; the heading is the way you face). ← → radius, L lift, Del remove, G new
bay, Enter save. Saved workshops live in `aty_mechanic_locations` and override `config/locations.lua`
by id; every client picks them up at once. `/mechanic_admin reset <id>` drops the in-game copy.

## Grade permissions

Tablet → Management → Permissions: the lowest job grade per action and workshop (quotes, own car,
shelf, supply orders, crafting, campaigns, shop level, permissions). Defaults come from the config;
`Config.Permissions.bossGrade` and above can change them.

## Tablet

`mech_tablet` item or `/mechtablet` (`Config.Tablet`, two looks: `'vi'` / `'aty'`): open work orders
and missing parts, supply orders ("order what is missing"), stock, quotes, invoices (with their lines
and every invoice of a plate), team.

## What is saved where

| Data | Kept for | Where |
|---|---|---|
| Build (every part above) | owned cars, when the payer is the owner | `aty_mechanic_builds` + the framework's vehicle props |
| Build on other cars | while the car exists | the entity (`aty_mechanic:build` state bag) |
| Mileage and wear | owned cars (cars with a build row) | `aty_mechanic_builds.mileage_m`, `aty_mechanic_wear_parts` |
| Nitro fill level | every plate with a kit | `aty_mechanic_nitro` |
| Workshops edited in game | until reset | `aty_mechanic_locations` (over `config/locations.lua`) |
| Grade permissions | per workshop | `aty_mechanic_perms` (missing = config default) |
| Air suspension level, lift | while the car exists | the entity (state bags) |
| Invoices, ledger, work orders | always | their tables |

A resource restart settles open work orders: installed lines are paid, the rest refunded.

`mechanic_check` (server console or admin) runs a live check of the newer modules (tables, wear,
OBD codes, glass, launch / air suspension, permissions, the workshop editor) and cleans up after itself.


## Items

`aty_inventory` ships them in `data/items.lua`. Other inventories need the same names:
`mech_engine_1`, `mech_engine_2`, `mech_engine_3`, `mech_engine_4`, `mech_trans_1`, `mech_trans_2`, `mech_trans_3`, `mech_brakes_1`, `mech_brakes_2`, `mech_brakes_3`, `mech_susp_1`, `mech_susp_2`, `mech_susp_3`, `mech_susp_4`, `mech_armor_1`, `mech_armor_2`, `mech_armor_3`, `mech_armor_4`, `mech_armor_5`, `mech_turbo`, `mech_wheels`, `mech_exhaust`, `mech_bodykit`, `mech_interior`, `mech_paint`, `mech_tint`, `mech_xenon`, `mech_neon`, `mech_smoke`, `mech_plate`, `mech_horn`, `mech_repairkit`, `mech_tyrekit`, `mech_intake`, `mech_nitro_kit`, `mech_nitro_bottle`, `mech_oil`, `mech_pads`, `mech_clutch`, `mech_tyreset`, `mech_tablet` (usable, not consumed), `mech_obd` (usable, not consumed), `mech_plugs`, `mech_coolant`, `mech_battery`, `mech_glass`, `mech_launch`, `mech_airsusp`,
`mech_gearbox`, `license_plate` (usable, not consumed: it carries its text in metadata), `fake_plate` (usable, not consumed),
`angle_grinder`, `odometer_tool`, `inspection_report` (usable, not consumed),
`screwdriver` (usable, not consumed: takes the closest car's plate off), `steel`, `rubber`, `aluminum`, `glass`, `electronickit`.

qb-core (`qb-core/shared/items.lua`):

```lua
    ['mech_engine_1'] = { name = 'mech_engine_1', label = 'Engine Part T1', weight = 4500, type = 'item', image = 'mech_engine_1.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_engine_2'] = { name = 'mech_engine_2', label = 'Engine Part T2', weight = 4500, type = 'item', image = 'mech_engine_2.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_engine_3'] = { name = 'mech_engine_3', label = 'Engine Part T3', weight = 4500, type = 'item', image = 'mech_engine_3.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_engine_4'] = { name = 'mech_engine_4', label = 'Engine Part T4', weight = 4500, type = 'item', image = 'mech_engine_4.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_trans_1'] = { name = 'mech_trans_1', label = 'Transmission T1', weight = 5000, type = 'item', image = 'mech_trans_1.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_trans_2'] = { name = 'mech_trans_2', label = 'Transmission T2', weight = 5000, type = 'item', image = 'mech_trans_2.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_trans_3'] = { name = 'mech_trans_3', label = 'Transmission T3', weight = 5000, type = 'item', image = 'mech_trans_3.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_brakes_1'] = { name = 'mech_brakes_1', label = 'Brake Kit T1', weight = 2500, type = 'item', image = 'mech_brakes_1.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_brakes_2'] = { name = 'mech_brakes_2', label = 'Brake Kit T2', weight = 2500, type = 'item', image = 'mech_brakes_2.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_brakes_3'] = { name = 'mech_brakes_3', label = 'Brake Kit T3', weight = 2500, type = 'item', image = 'mech_brakes_3.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_susp_1'] = { name = 'mech_susp_1', label = 'Suspension T1', weight = 3500, type = 'item', image = 'mech_susp_1.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_susp_2'] = { name = 'mech_susp_2', label = 'Suspension T2', weight = 3500, type = 'item', image = 'mech_susp_2.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_susp_3'] = { name = 'mech_susp_3', label = 'Suspension T3', weight = 3500, type = 'item', image = 'mech_susp_3.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_susp_4'] = { name = 'mech_susp_4', label = 'Suspension T4', weight = 3500, type = 'item', image = 'mech_susp_4.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_armor_1'] = { name = 'mech_armor_1', label = 'Armour Plate T1', weight = 6000, type = 'item', image = 'mech_armor_1.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_armor_2'] = { name = 'mech_armor_2', label = 'Armour Plate T2', weight = 6000, type = 'item', image = 'mech_armor_2.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_armor_3'] = { name = 'mech_armor_3', label = 'Armour Plate T3', weight = 6000, type = 'item', image = 'mech_armor_3.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_armor_4'] = { name = 'mech_armor_4', label = 'Armour Plate T4', weight = 6000, type = 'item', image = 'mech_armor_4.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_armor_5'] = { name = 'mech_armor_5', label = 'Armour Plate T5', weight = 6000, type = 'item', image = 'mech_armor_5.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_turbo'] = { name = 'mech_turbo', label = 'Turbo Kit', weight = 3000, type = 'item', image = 'mech_turbo.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_wheels'] = { name = 'mech_wheels', label = 'Wheel Set', weight = 8000, type = 'item', image = 'mech_wheels.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_exhaust'] = { name = 'mech_exhaust', label = 'Exhaust', weight = 3000, type = 'item', image = 'mech_exhaust.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_bodykit'] = { name = 'mech_bodykit', label = 'Body Part', weight = 2500, type = 'item', image = 'mech_bodykit.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_interior'] = { name = 'mech_interior', label = 'Interior Part', weight = 1200, type = 'item', image = 'mech_interior.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_paint'] = { name = 'mech_paint', label = 'Paint Can', weight = 1500, type = 'item', image = 'mech_paint.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_tint'] = { name = 'mech_tint', label = 'Window Film', weight = 400, type = 'item', image = 'mech_tint.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_xenon'] = { name = 'mech_xenon', label = 'Xenon Kit', weight = 900, type = 'item', image = 'mech_xenon.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_neon'] = { name = 'mech_neon', label = 'Neon Kit', weight = 1400, type = 'item', image = 'mech_neon.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_smoke'] = { name = 'mech_smoke', label = 'Tyre Smoke Kit', weight = 1200, type = 'item', image = 'mech_smoke.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_plate'] = { name = 'mech_plate', label = 'Plate Kit', weight = 600, type = 'item', image = 'mech_plate.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_horn'] = { name = 'mech_horn', label = 'Horn Kit', weight = 900, type = 'item', image = 'mech_horn.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_repairkit'] = { name = 'mech_repairkit', label = 'Repair Kit', weight = 2500, type = 'item', image = 'mech_repairkit.png', unique = false, useable = true, shouldClose = true, description = '' },
    ['mech_tyrekit'] = { name = 'mech_tyrekit', label = 'Tyre Repair Kit', weight = 1500, type = 'item', image = 'mech_tyrekit.png', unique = false, useable = true, shouldClose = true, description = '' },
    ['mech_intake'] = { name = 'mech_intake', label = 'Air Intake', weight = 2000, type = 'item', image = 'mech_intake.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_nitro_kit'] = { name = 'mech_nitro_kit', label = 'Nitro Kit', weight = 6000, type = 'item', image = 'mech_nitro_kit.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_nitro_bottle'] = { name = 'mech_nitro_bottle', label = 'Nitro Bottle', weight = 3000, type = 'item', image = 'mech_nitro_bottle.png', unique = false, useable = true, shouldClose = true, description = '' },
    ['mech_oil'] = { name = 'mech_oil', label = 'Engine Oil', weight = 1500, type = 'item', image = 'mech_oil.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_pads'] = { name = 'mech_pads', label = 'Brake Pads', weight = 1200, type = 'item', image = 'mech_pads.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_clutch'] = { name = 'mech_clutch', label = 'Clutch Kit', weight = 3500, type = 'item', image = 'mech_clutch.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_tyreset'] = { name = 'mech_tyreset', label = 'Tyre Set', weight = 9000, type = 'item', image = 'mech_tyreset.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_obd'] = { name = 'mech_obd', label = 'OBD Scanner', weight = 600, type = 'item', image = 'mech_obd.png', unique = true, useable = true, shouldClose = true, description = '' },
    ['mech_plugs'] = { name = 'mech_plugs', label = 'Spark Plugs', weight = 400, type = 'item', image = 'mech_plugs.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_coolant'] = { name = 'mech_coolant', label = 'Coolant', weight = 2000, type = 'item', image = 'mech_coolant.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_battery'] = { name = 'mech_battery', label = 'Car Battery', weight = 9000, type = 'item', image = 'mech_battery.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_glass'] = { name = 'mech_glass', label = 'Window Glass', weight = 3000, type = 'item', image = 'mech_glass.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_launch'] = { name = 'mech_launch', label = 'Launch Control Module', weight = 800, type = 'item', image = 'mech_launch.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['mech_airsusp'] = { name = 'mech_airsusp', label = 'Air Suspension Kit', weight = 12000, type = 'item', image = 'mech_airsusp.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['steel'] = { name = 'steel', label = 'Steel', weight = 600, type = 'item', image = 'steel.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['rubber'] = { name = 'rubber', label = 'Rubber', weight = 300, type = 'item', image = 'rubber.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['aluminum'] = { name = 'aluminum', label = 'Aluminium', weight = 400, type = 'item', image = 'aluminum.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['glass'] = { name = 'glass', label = 'Glass', weight = 500, type = 'item', image = 'glass.png', unique = false, useable = false, shouldClose = false, description = '' },
    ['electronickit'] = { name = 'electronickit', label = 'Electronic Kit', weight = 300, type = 'item', image = 'electronickit.png', unique = false, useable = false, shouldClose = false, description = '' },
```

ox_inventory (`data/items.lua`):

```lua
    ['mech_engine_1'] = { label = 'Engine Part T1', weight = 4500, stack = true },
    ['mech_engine_2'] = { label = 'Engine Part T2', weight = 4500, stack = true },
    ['mech_engine_3'] = { label = 'Engine Part T3', weight = 4500, stack = true },
    ['mech_engine_4'] = { label = 'Engine Part T4', weight = 4500, stack = true },
    ['mech_trans_1'] = { label = 'Transmission T1', weight = 5000, stack = true },
    ['mech_trans_2'] = { label = 'Transmission T2', weight = 5000, stack = true },
    ['mech_trans_3'] = { label = 'Transmission T3', weight = 5000, stack = true },
    ['mech_brakes_1'] = { label = 'Brake Kit T1', weight = 2500, stack = true },
    ['mech_brakes_2'] = { label = 'Brake Kit T2', weight = 2500, stack = true },
    ['mech_brakes_3'] = { label = 'Brake Kit T3', weight = 2500, stack = true },
    ['mech_susp_1'] = { label = 'Suspension T1', weight = 3500, stack = true },
    ['mech_susp_2'] = { label = 'Suspension T2', weight = 3500, stack = true },
    ['mech_susp_3'] = { label = 'Suspension T3', weight = 3500, stack = true },
    ['mech_susp_4'] = { label = 'Suspension T4', weight = 3500, stack = true },
    ['mech_armor_1'] = { label = 'Armour Plate T1', weight = 6000, stack = true },
    ['mech_armor_2'] = { label = 'Armour Plate T2', weight = 6000, stack = true },
    ['mech_armor_3'] = { label = 'Armour Plate T3', weight = 6000, stack = true },
    ['mech_armor_4'] = { label = 'Armour Plate T4', weight = 6000, stack = true },
    ['mech_armor_5'] = { label = 'Armour Plate T5', weight = 6000, stack = true },
    ['mech_turbo'] = { label = 'Turbo Kit', weight = 3000, stack = true },
    ['mech_wheels'] = { label = 'Wheel Set', weight = 8000, stack = true },
    ['mech_exhaust'] = { label = 'Exhaust', weight = 3000, stack = true },
    ['mech_bodykit'] = { label = 'Body Part', weight = 2500, stack = true },
    ['mech_interior'] = { label = 'Interior Part', weight = 1200, stack = true },
    ['mech_paint'] = { label = 'Paint Can', weight = 1500, stack = true },
    ['mech_tint'] = { label = 'Window Film', weight = 400, stack = true },
    ['mech_xenon'] = { label = 'Xenon Kit', weight = 900, stack = true },
    ['mech_neon'] = { label = 'Neon Kit', weight = 1400, stack = true },
    ['mech_smoke'] = { label = 'Tyre Smoke Kit', weight = 1200, stack = true },
    ['mech_plate'] = { label = 'Plate Kit', weight = 600, stack = true },
    ['mech_horn'] = { label = 'Horn Kit', weight = 900, stack = true },
    ['mech_repairkit'] = { label = 'Repair Kit', weight = 2500, stack = true, consume = 0 },
    ['mech_tyrekit'] = { label = 'Tyre Repair Kit', weight = 1500, stack = true, consume = 0 },
    ['mech_intake'] = { label = 'Air Intake', weight = 2000, stack = true },
    ['mech_nitro_kit'] = { label = 'Nitro Kit', weight = 6000, stack = true },
    ['mech_nitro_bottle'] = { label = 'Nitro Bottle', weight = 3000, stack = true, consume = 0 },
    ['mech_oil'] = { label = 'Engine Oil', weight = 1500, stack = true },
    ['mech_pads'] = { label = 'Brake Pads', weight = 1200, stack = true },
    ['mech_clutch'] = { label = 'Clutch Kit', weight = 3500, stack = true },
    ['mech_tyreset'] = { label = 'Tyre Set', weight = 9000, stack = true },
    ['mech_obd'] = { label = 'OBD Scanner', weight = 600, stack = false, consume = 0 },
    ['mech_plugs'] = { label = 'Spark Plugs', weight = 400, stack = true },
    ['mech_coolant'] = { label = 'Coolant', weight = 2000, stack = true },
    ['mech_battery'] = { label = 'Car Battery', weight = 9000, stack = true },
    ['mech_glass'] = { label = 'Window Glass', weight = 3000, stack = true },
    ['mech_launch'] = { label = 'Launch Control Module', weight = 800, stack = true },
    ['mech_airsusp'] = { label = 'Air Suspension Kit', weight = 12000, stack = true },
    ['steel'] = { label = 'Steel', weight = 600, stack = true },
    ['rubber'] = { label = 'Rubber', weight = 300, stack = true },
    ['aluminum'] = { label = 'Aluminium', weight = 400, stack = true },
    ['glass'] = { label = 'Glass', weight = 500, stack = true },
    ['electronickit'] = { label = 'Electronic Kit', weight = 300, stack = true },
```

## Manual gearbox

Performance → Manual Gearbox (`mech_gearbox`). Sequential: Left Shift up, Left Ctrl down, F9 manual /
automatic for the driver (rebind in Settings → Key Bindings → FiveM). It stalls when lugged in 2nd and up
or pulled away in 3rd and up (N or 1st and throttle start it again), a downshift past the redline or a long
time on the limiter wears the engine (clutch / plugs). `Config.Gearbox`. The game's own shifting is
switched off with `CF_GEARBOX_MANUAL` (game build 3095+, the car's handling.meta needs `strAdvancedFlags`);
other cars are held in gear every frame.

## Plates

- Custom plate text: Cosmetics → Plates → Plate text (2–8 letters / digits, blocked words and reserved
  prefixes refused, free plates only). The registration really moves (framework vehicle table, garage,
  keys, service book, every table in `Config.Plates.follow`) when the car leaves the menu / work order.
- Plates on and off: use a `screwdriver` at a car to take its plate off (it becomes a `license_plate`
  carrying the text); use a `license_plate` or a `fake_plate` kit at a car without a plate. The car keeps
  its real plate in the state bag `aty_mechanic:realPlate`; aty_garage_v2 refuses to store it until its own
  plate is back on.
- Police query: `/platecheck [plate]` or the target on a car (police / sheriff, `Config.Plates.police`).
- Chassis number (`Config.Plates.vin`): every registered car has a VIN from its register row, so it
  survives plate changes. The police "Check the VIN" at the car (4 s): the VIN, the plate it is
  registered with and the owner, whatever plate the car wears. An `angle_grinder` used at a car
  grinds it off (until the car despawns); the check then only finds the marks.
- ANPR (`Config.Anpr`): police in a car turn the patrol reader on with `/anpr` (bind a key in the
  FiveM key bindings); the front and rear cameras read the closest car and the HUD shows its flags
  (no plate, a fake kit's plate, a plate of another car, impounded, MDT BOLO, unpaid fines). Fixed
  cameras: `/mechanic_anpr add <label>` where you stand, `list`, `remove <id>`; a flagged car driving
  past alerts the police on duty (aty_dispatchv2 when it runs, else a notice and a blip). Reads are
  kept `keepDays`; the plate query and aty_mdt's Plate check show where a plate was seen last.

## For other scripts (exports)

Server (full list with return shapes at the top of `server/open.lua`):

```lua
exports.aty_mechanic:QueryPlate('61QTZ021')   -- register + street: owner, impound, fines, services,
                                              -- disguised (its car wears another plate), wornByOther
exports.aty_mechanic:QueryVehicle(netId)      -- the same for a car, + noPlate / swapped / vin / wrongCar
exports.aty_mechanic:GetRealPlate(netId)      -- the plate the car is registered with
exports.aty_mechanic:IsPlateAvailable('ENES34')
exports.aty_mechanic:HasManualGearbox(netIdOrPlate)
AddEventHandler('aty_mechanic:plateChanged', function(old, new) end)
```

Client:

```lua
exports.aty_mechanic:GetGearState()     -- nil, or { gear = 'R'|'N'|'1'.., manual, rpm, stalled }
exports.aty_mechanic:IsManualGearbox()
exports.aty_mechanic:SetGearboxMode('manual' | 'auto')
exports.aty_mechanic:ShiftUp() / ShiftDown()
exports.aty_mechanic:OpenPlateQuery(plateOrNetId)   -- the police plate panel
AddEventHandler('aty_mechanic:gearChanged', function(gear, previous) end)
AddEventHandler('aty_mechanic:engineStalled', function(vehicle) end)
```

aty_mdt uses `QueryPlate` for its vehicle "Plate check" tab (`Config.MechanicIntegration` there).

Admin commands: `/mechanic_selftest <plate>`, `/mechanic_orders`, `/mechanic_stock`, `/mechanic_resetbuild`,
`/mechanic_unlock`, `/mechanic_setlevel`, `/mechanic_quotes`.
