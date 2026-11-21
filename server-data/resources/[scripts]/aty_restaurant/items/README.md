# ATY Restaurant — Inventory Items

Complete item list required by **aty_restaurant** (205 items), generated from `shared/config_items.lua`
(the script's single source of truth) plus menu/recipe ids referenced in `shared/config_recipes.lua`.
All labels are in **English**. Weights are in **grams**.

## Files

| File | For | How to use |
|------|-----|-----------|
| `ox_items.lua` | **ox_inventory** | Copy the entries into `ox_inventory/data/items.lua` (inside the returned table). |
| `qb_items.lua` | **qb-core / qb-inventory** | Copy the entries into `qb-core/shared/items.lua` (inside `QBShared.Items = { ... }`). |

## Images

Each item expects an image named `<item_name>.png` in your inventory's image folder:

- **ox_inventory:** `ox_inventory/web/images/`
- **qb-inventory:** `qb-inventory/html/images/` (or your inventory's images path)

Ready-made `.png` icons for every item are in `items/images/`. Copy the whole folder's contents into
your inventory's image folder and the names already match. Restart the inventory resource afterwards —
ox_inventory caches its UI, so new images do not show until it restarts and players reconnect.

## Notes

- `useable = true` is set on all items (qb) so the restaurant's consumption system can trigger `use` events.
  Purely raw ingredients simply won't have a use effect — harmless.
- **ox_inventory users:** food and drink in `ox_items.lua` carry `client.export = 'aty_restaurant.useItem'`.
  ox_inventory does not honour qb-core's `CreateUseableItem`, so without that line using an item does
  nothing at all — no animation, no hunger, no error. If you author your own recipe items, copy the same
  `client` block onto them:

  ```lua
  ['my_recipe_item'] = {
      label = 'My Recipe Item',
      weight = 200,
      client = {
          export = 'aty_restaurant.useItem',
          usetime = 5000,
          anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger', flag = 49 },
          prop = { model = 'prop_cs_burger_01', pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, 0.0) },
      },
  },
  ```

  Only `export` matters. The inventory removes the item; the eating or drinking animation,
  the prop and the hunger fill are the script's own, so they work on ox_inventory forks that
  ignore `anim` / `prop`. Those two fields and `usetime` are harmless if present.
- The last 7 ids (`cheeseburger`, `donut`, `fries`, `fruit_drink`, `hamburger`, `hotdog`, `syrup_drink`)
  are menu/recipe ids referenced by `config_recipes.lua`; included for completeness in case your setup
  serves them directly. Remove them if unused.
- Regenerate after editing `config_items.lua`: re-run the generator (labels come from `shared/locales.lua`).
