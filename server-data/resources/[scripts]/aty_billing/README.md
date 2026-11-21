# aty_billing

Invoicing for FiveM servers: personal and society invoices, part payments, overdue interest, debt enforcement, recurring invoices, a business panel, and an optional forgery crime loop. Runs on QBCore and ESX through `aty_lib`.

## Requirements

- `aty_lib` 1.6.0 or newer, started before this resource
- A database driver (oxmysql, ghmattimysql or mysql-async), used through aty_lib
- QBCore or ESX
- For society money: `qb-banking` or `qb-management` on QBCore, `esx_addonaccount` on ESX
- Optional: `ox_target` or `qb-target` for the "Bill Player" option
- Optional: a [Fivemanage](https://fivemanage.com) media API key to store drawn signatures

## Install

1. Put the `aty_billing` folder in your resources.
2. Add it to `server.cfg` after aty_lib:

   ```cfg
   ensure aty_lib
   ensure aty_billing
   ```

3. Start the server. The tables are created from `billing.sql` on the first start; there is nothing to import by hand.
4. Add the items below to your inventory.
5. Open `shared/config.lua` and match `Config.Societies` and `Config.Permissions` to the job names of your server.

### Items

| Item | Used for | Setting |
|---|---|---|
| `receipt` | A copy of an invoice in the receiver's inventory; using it opens the invoice | `Config.Receipt.item` |
| `paper` | Consumed for each forged invoice | `Config.Forgery.items.paper` |
| `forgery_kit` | Opens the forgery desk anywhere, at a lower quality ceiling | `Config.Forgery.items.kit` |
| `forged_invoice` | The forged document; using it shows it | `Config.Forgery.items.forged` |
| `black_money` | What the broker pays with | `Config.Forgery.items.payout` |

`receipt` and `forged_invoice` carry data, so they must not stack. If your server uses another dirty money item (for example `markedbills`), set it in `Config.Forgery.items.payout`. The forgery items are only needed while `Config.Forgery.enabled` is on.

qb-core (`qb-core/shared/items.lua`):

```lua
receipt        = { name = 'receipt', label = 'Receipt', weight = 10, type = 'item', image = 'receipt.png', unique = true, useable = true, shouldClose = true, description = 'A copy of an invoice' },
paper          = { name = 'paper', label = 'Paper', weight = 10, type = 'item', image = 'paper.png', unique = false, useable = false, shouldClose = false, description = 'Blank paper' },
forgery_kit    = { name = 'forgery_kit', label = 'Forgery kit', weight = 1000, type = 'item', image = 'forgery_kit.png', unique = false, useable = true, shouldClose = true, description = 'Inks, stamps and a steady hand' },
forged_invoice = { name = 'forged_invoice', label = 'Forged invoice', weight = 10, type = 'item', image = 'forged_invoice.png', unique = true, useable = true, shouldClose = true, description = 'It looks real enough' },
```

ox_inventory (`ox_inventory/data/items.lua`):

```lua
['receipt']        = { label = 'Receipt', weight = 10, stack = false, close = true, description = 'A copy of an invoice' },
['paper']          = { label = 'Paper', weight = 10, stack = true },
['forgery_kit']    = { label = 'Forgery kit', weight = 1000, stack = true, close = true },
['forged_invoice'] = { label = 'Forged invoice', weight = 10, stack = false, close = true },
```

Item images are not included; add your own under the same names.

### Signatures

Drawn signatures are uploaded to Fivemanage and only the link is stored. Add the key to `server.cfg` with a plain `set`, so it is never sent to clients:

```cfg
set FIVEMANAGE_MEDIA_API_KEY "your-media-api-key"
```

Without a key signatures are not stored; invoices still go through.

## Commands and keys

| Command | Key | What it does |
|---|---|---|
| `/billing` | F7 | Opens the menu |
| `/quickbill [id]` | F6 | Opens the quick invoice panel, with nearby players or with that ID preselected |
| `/billingadmin` | | Admin panel, for game admins (`Config.AdminGroups`) |
| `/billingcoords` | | Prints your position to the F8 console as a `vector4`, for the forgery and licence locations in the config |

Players can rebind the keys in Settings > Key Bindings > FiveM. Command names and default keys are set at the top of `shared/config.lua`.

## Configuration

Everything is in `shared/config.lua`, with a comment on every option. The parts most servers change first:

- `Config.Societies`: one entry per job that bills in its own name (label, account, company name, address, logo).
- `Config.Permissions`: the minimum job grade for society invoices, cancelling, city records, inspecting players, suspending billing rights and managing the company.
- `Config.Economy`: VAT, commission, due dates, interest, part payments, automatic collection.
- `Config.Enforcement`: the debt stages and the bank deductions.
- `Config.Forgery`: the crime loop. Set the desk, broker, tax office and evidence lab positions for your map (`/billingcoords`), or turn it off with `enabled = false`.
- `Config.License`: optional billing licences, off by default.
- `Config.Logs`: Discord webhook.

Texts are in `locales/en.lua` and `locales/tr.lua`; the language is `Config.Language`.

## For other scripts

- [API.md](API.md): server exports and events to issue, read and pay invoices, recurring invoices and debt enforcement.
- [PHONE.md](PHONE.md): data exports and the badge event for phone apps.

The legacy `esx_billing:sendBill` event is also handled while `Config.Behaviour.legacyEsxBilling` is on.

## Support

Discord: https://discord.gg/dvPMYsRFNx
