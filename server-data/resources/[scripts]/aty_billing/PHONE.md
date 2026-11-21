# aty_billing — Phone integration

FiveM has no single phone standard, so aty_billing is not tied to one phone. It gives every phone app what it needs, and an adapter stays at 20 to 30 lines.

---

## Server exports

| Export | Returns | Note |
|---|---|---|
| `getPhoneData(who, opts)` | `{ summary, invoices }` | Everything the app loads when it opens, **in one query** |
| `getPhoneSummary(who)` | `{ count, total, overdue, nextDue }` | For the badge only |
| `payAsPlayer(src, ref, method, amount)` | `ok, error` | The player's own payment; ownership is verified |

`who` = `source` or a permanent identifier. `opts` = `{ limit = 50, openOnly = true }`.

They are called the same way as in [API.md](API.md): inline from a thread, or with a callback as the last argument.

### `summary`

```lua
{ count = 3, total = 4250.0, overdue = 1, nextDue = 1785312000000 }
```

`total` is the **remaining** debt; part payments are already taken off. `nextDue` is the closest due date (ms epoch), or `nil` when no invoice is open.

### `invoices` (trimmed for a phone)

```lua
{
  ref = 'INV-7K2F4', description = 'Speeding ticket',
  from = 'LSPD', status = 'overdue',
  total = 1416.0, paid = 566.0, remaining = 850.0,
  sentDate = 1785225600000, dueDate = 1785484800000, open = true,
}
```

The signature, the line items, the company details and the permanent identifiers are **left out**; a phone list does not show them.

---

## For the badge: a pushed event

The app **should not poll**. Whenever a player's invoices change (an invoice arrived, was paid, got a part payment, was cancelled, transferred or became overdue), one event goes to that client:

```lua
-- on the CLIENT side of the phone resource
RegisterNetEvent('aty_billing:phone', function(summary)
    -- summary = { count, total, overdue, nextDue }
    exports['my-phone']:SetAppBadge('billing', summary.count)
end)
```

An app that asks once a second costs performance for nothing; this event is there to make that unnecessary.

---

## Opening the menu from the phone

Opening the full interface (new invoice, pay by reference, details) from the phone is the cheapest integration, because you do not have to write a screen of your own:

```lua
-- client
exports['aty_billing']:open()                       -- the menu
exports['aty_billing']:open({ view = 'create' })    -- the new invoice step
```

---

## Adapter examples

The snippets below show where the three exports and the event go. Export and field names on the phone's side change between phone versions; check your phone's own documentation for them.

### qb-phone

Add the app in `qb-phone/config.lua`:

```lua
Config.Apps['billing'] = {
    ['app'] = 'billing',
    ['color'] = '#69ffec',
    ['job'] = false,
    ['blockedjobs'] = {},
    ['tooltipText'] = 'Bills',
    ['slot'] = 12,
    ['icon'] = 'fas fa-file-invoice-dollar',
}
```

Serve the data on the server:

```lua
QBCore.Functions.CreateCallback('my-phone:getBilling', function(src, cb)
    exports['aty_billing']:getPhoneData(src, { openOnly = false }, function(data)
        cb(data)
    end)
end)

RegisterNetEvent('my-phone:payInvoice', function(ref, method, amount)
    local src = source
    exports['aty_billing']:payAsPlayer(src, ref, method, amount, function(ok, err)
        TriggerClientEvent('my-phone:payResult', src, ok, err)
    end)
end)
```

The callback form is used here because phone callbacks are often called from a context that cannot yield.

### lb-phone

lb-phone registers custom apps with `AddCustomApp`:

```lua
-- client
exports["lb-phone"]:AddCustomApp({
    identifier = "billing",
    name = "Bills",
    description = "See and pay your invoices",
    developer = "ATY",
    defaultApp = true,
    ui = "https://cfx-nui-my-billing-app/index.html",
    icon = "https://cfx-nui-my-billing-app/icon.png",
})

RegisterNetEvent('aty_billing:phone', function(summary)
    exports["lb-phone"]:SetAppNotifications("billing", summary.count)
end)
```

### qs-phone / npwd

Both want their own app registration, but the data side is the same: fill the list with `getPhoneData`, refresh the badge on `aty_billing:phone`, and pay with `payAsPlayer`.
