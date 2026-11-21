# aty_arcade item install

The bridge (aty_lib) has no call that registers a new item definition in an inventory, so the
items are added by hand, once. Without them `Modules.AddItem` answers `unknown_item`; the prize is
then kept in the pending queue (`aty_arcade_pending`), nothing is lost.

| Your inventory | File | Where it goes |
|---|---|---|
| qb-core based (qb-inventory, ps-inventory, ...) | `qb/items.lua` | inside `QBCore.Shared.Items = { ... }` in `qb-core/shared/items.lua` |
| ox_inventory (qb, qbx or esx) | `ox/items.lua` | inside the returned table of `ox_inventory/data/items.lua` |
| ESX with the `items` table | `esx/items.sql` | run once against the database |

33 items: 23 machine kits (`arcade_kit_*`), `arcade_token`, `arcade_ticket`, `arcade_photostrip`,
`arcade_fortune_card` and the 6 claw prizes `arcade_plush_01` to `arcade_plush_06`. Names come from `Config.Items`
(`shared/config_prizes.lua`) and `Config.Claw.Prizes[].item` (`shared/config_claw.lua`); if you rename
an item there, rename it in your snippet too.

Icons: `install/images/<item>.png` (256 x 256, transparent), one per item. Copy them into your inventory's images folder.

`aty_inventory` keeps its own item format: the 33 entries are already in `aty_inventory/data/items.lua`
(block "aty_arcade", kits `usable = true, consume = false` because the placement takes the kit itself).
This folder has no separate snippet for it.
