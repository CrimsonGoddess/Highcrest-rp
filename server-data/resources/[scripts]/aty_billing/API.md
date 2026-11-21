# aty_billing — External API

Server exports and events that let other scripts (tax, rent, court, shops, mechanics, towing...) issue invoices, read them and react to what happens to them.

With `Config.Api.enabled = false` this layer is not loaded at all.

---

## Two ways to call

Every export goes to the database, and a database call **yields**. Both forms are supported:

```lua
-- 1) Inline: returns the result directly
CreateThread(function()
    local ok, ref = exports['aty_billing']:createInvoice({ ... })
end)

-- 2) Callback: the last argument is a function
exports['aty_billing']:createInvoice({ ... }, function(ok, ref)
    print(ok, ref)
end)
```

In practice the inline form works from most places (the main body of a resource and event handlers included; FiveM already runs those inside a coroutine). If you are in a context that really cannot yield, the export does not fail silently: it prints what to do in the console and returns `nil`.

**The callback form is safe from every context**; use it when in doubt.

---

## Issuing an invoice

```lua
exports['aty_billing']:createInvoice(payload)  --> ok, refOrError
```

`payload` fields:

| Field | Type | Note |
|---|---|---|
| `target` | number | The receiver's `source` |
| `identifier` | string | The receiver's permanent identifier. **Offline players can be billed too** |
| `receiverName` | string | Name shown on the invoice for an offline receiver |
| `description` | string | **Required** |
| `amount` | number | Required when `items` is not given |
| `items` | table[] | `{ name, qty, price }`. When given, the amount is calculated from it and `amount` is ignored |
| `society` | string | A `Config.Societies` key; the money goes to that account |
| `authorName` | string | Issuer name shown on the invoice (default `Config.Api.systemName`) |
| `notes` | string | |
| `dueDays` | number | Capped to `Config.Api.maxDueDays` |
| `vatEnabled` | boolean | Society invoices only |
| `autoAccept` | boolean | Skip the accept / decline prompt (default `Config.Api.autoAccept`) |
| `giveReceipt` | boolean | Add the receipt item to the receiver's inventory |
| `design` | string | `modern` \| `classic` \| `compact` |

**One of** `target` or `identifier` is required.

### Example: monthly rent (the receiver may be offline)

```lua
CreateThread(function()
    local ok, ref = exports['aty_billing']:createInvoice({
        identifier  = 'char1:abc123',
        description = 'Vespucci Blvd. 12 - July rent',
        amount      = 2500,
        dueDays     = 7,
        authorName  = 'Dynasty 8',
        autoAccept  = true,   -- rent cannot be declined
    })

    if not ok then print('could not issue the rent invoice: ' .. ref) end
end)
```

### Example: repair invoice with line items, money to the company account

```lua
exports['aty_billing']:createInvoice({
    target      = playerId,
    society     = 'mechanic',
    description = 'Engine rebuild',
    items = {
        { name = 'Turbo',  qty = 1, price = 12000 },
        { name = 'Labour', qty = 3, price = 500 },
    },
    vatEnabled  = true,
    giveReceipt = true,
    autoAccept  = false,   -- the player may accept or decline
}, function(ok, ref)
    if ok then print('invoice ' .. ref) end
end)
```

### Where the money of a system invoice goes

- With `society`: to that company's account.
- Without `society`: nowhere; the money leaves the economy. That is the right behaviour for taxes, fines and fees. (The issuer is `Config.Api.systemIdentifier`, so nothing is queued as a payout either.)

The commission (`fee`) of a system invoice is always 0: there is no employee to collect it.

---

## Other exports

| Export | Returns | Note |
|---|---|---|
| `cancelInvoice(ref, reason)` | `ok, error` | No permission check; the caller is already server authority |
| `payInvoice(ref, method, amount)` | `ok, error` | Collects from the receiver's own money. If the balance is short or the receiver is offline, **nothing is paid**. With `amount` it is a part payment |
| `getInvoice(ref)` | `table\|nil` | Includes permanent identifiers |
| `getInvoices(who, limit)` | `{ received, sent }` | `who` = source or identifier |
| `getDebtSummary(who)` | `{ count, total }` | Unpaid debt, interest included |
| `getUnpaidTotal(who)` | `number` | Shortcut for a single number |
| `hasUnpaidInvoices(who)` | `boolean` | A cheap check for sanction scripts |
| `getSocietyInvoices(society, limit)` | `table[]` | |
| `getPayments(ref)` | `table[]` | The list of part payments |
| `getRemaining(ref)` | `number` | Remaining debt |

`method` = `'bank'` \| `'cash'` (default `bank`).

---

## Events

All of them fire on the server with a single table argument. The table carries every field of the invoice, **permanent identifiers included** (`authorIdentifier`, `receiverIdentifier`), because the listening script has to know who the player is.

| Event | When | Extra field |
|---|---|---|
| `aty_billing:invoiceCreated` | An invoice was issued (by a player or the API) | |
| `aty_billing:invoiceAccepted` | The receiver accepted | `respondedBy` |
| `aty_billing:invoiceDeclined` | The receiver declined | `respondedBy` |
| `aty_billing:invoiceCancelled` | It was cancelled | `cancelledBy` |
| `aty_billing:invoiceTransferred` | It was transferred to someone else | `fromName`, `toName` |
| `aty_billing:invoicePartiallyPaid` | A part payment was made (the invoice is still open) | `paidNow`, `remaining`, `method`, `payerName` |
| `aty_billing:invoiceOverdue` | It passed its due date (**only the first time**) | `interest` |

```lua
AddEventHandler('aty_billing:invoiceOverdue', function(invoice)
    -- a warrant for whoever does not pay
    exports['my_mdt']:addWarrant(invoice.receiverIdentifier, invoice.ref)
end)
```

`invoiceOverdue` fires only when the invoice first becomes overdue, not on every scan; otherwise a sanction script listening to it would punish the same debt every five minutes.

### `aty_billing:invoicePaid`

This event has a **positional** signature:

```lua
AddEventHandler('aty_billing:invoicePaid',
    function(id, ref, authorIdentifier, receiverIdentifier, total, invoice)
        -- `invoice` (6th) is the whole invoice
    end)
```

---

## esx_billing compatibility

While `Config.Behaviour.legacyEsxBilling = true`, the old event is handled too:

```lua
TriggerEvent('esx_billing:sendBill', targetId, 'society_police', 'Fine', 500)
```

This path carries no signature, line items or due date. Use `createInvoice` for new integrations.

---

## Debt enforcement

Graduated consequences for unpaid debt. **Scope:** this script does not jail anyone, suspend a driving licence or open a warrant; those belong to other resources. It does two things:

1. **The one sanction it owns:** deducting from the bank toward the debt.
2. **Firing an event on every stage change**, so you can connect the rest.

The stage follows the player's **longest overdue** invoice; while the total debt is under `Config.Enforcement.minDebt`, no stage is triggered.

### Stages (`Config.Enforcement.stages`)

| id | Overdue | Deduction |
|---|---|---|
| `warning` | 2 days | |
| `restricted` | 5 days | |
| `garnish` | 10 days | 25% |
| `legal` | 20 days | 50% |

A deduction applies to the bank balance **above** `garnishMinBalance` (100) and is booked against the oldest overdue invoice, so the player is never left with nothing. At least `garnishIntervalMinutes` (60) pass between two deductions: the scan runs every five minutes, so without it a 25% deduction would empty the account in half an hour.

The money goes to the creditor like a normal payment and shows up in the payment list; deductions are built on the part payment system.

### Event

```lua
AddEventHandler('aty_billing:enforcementStage', function(e)
    -- e.stage: '' | warning | restricted | garnish | legal
    -- e.escalated: true = moved up, false = moved down (debt cleared)
    if e.stage == 'legal' then
        exports['my_mdt']:addWarrant(e.identifier, ('Unpaid debt: %s'):format(e.debt))
    elseif e.stageIndex == 0 then
        exports['my_mdt']:clearWarrant(e.identifier)
    end
end)
```

Fields: `identifier`, `stage`, `stageIndex`, `previousStage`, `previousIndex`, `escalated`, `debt`, `overdueDays`.

The event fires only **when the stage changes**. If it fired on every scan, a listening script would apply the same penalty every five minutes.

### Exports

| Export | Returns |
|---|---|
| `getEnforcement(who)` | `{ stage, stageIndex, debt, overdueDays }` |
| `refreshEnforcement(who)` | `boolean`, re-evaluates now |

A player who clears the debt drops a stage **immediately** (it is tied to the payment flow); `refreshEnforcement` is for cases where something outside changes the debt.

### When it is evaluated

- On every scan (5 minutes), for **online** players only
- When a player logs in (debt may have built up while offline)
- When an invoice is paid in full (so the sanction lifts at once)

For a player with no debt who is already clean, the scan exits early after a single sum query; the invoice history is not read.

---

## Recurring invoices (rent / dues / subscriptions)

A plan is set up and the server issues the invoice on schedule by itself. It runs even when the receiver is offline.

```lua
CreateThread(function()
    local ok, id = exports['aty_billing']:createRecurring({
        identifier   = 'char1:abc123',
        receiverName = 'Alex Carter',
        label        = 'Vespucci Blvd. 12',
        description  = 'Monthly rent',
        amount       = 2500,
        intervalDays = 30,        -- or intervalMinutes
        dueDays      = 7,
        authorName   = 'Dynasty 8',
        firstRunNow  = true,      -- first invoice right away (rent in advance)
        maxRuns      = 12,        -- leave out for no end
        source       = 'my_housing',
    })
end)
```

| Export | Returns | Note |
|---|---|---|
| `createRecurring(payload)` | `ok, idOrError` | With `society` the money goes to that account |
| `cancelRecurring(id)` | `ok, error` | Deletes the plan; invoices already issued are not touched |
| `setRecurringActive(id, bool)` | `ok, error` | Pause / resume |
| `getRecurring(who)` | `table[]` | The player's plans |
| `getSocietyRecurring(society)` | `table[]` | The company's plans |

Events: `aty_billing:recurringIssued` (`id`, `label`, `ref`, `receiverIdentifier`, `amount`, `runCount`, `maxRuns`) and `aty_billing:recurringEnded` (`reason` = `maxRuns` \| `cancelled` \| `error`).

### Three safeguards

**Missed periods are skipped.** If the server was down for three days, a daily plan issues the next period, not three invoices. `Config.Recurring.catchUpMissed = true` issues all of them.

**It pauses when debt piles up.** Once a plan has `Config.Recurring.maxUnpaid` unpaid invoices, no new one is issued. The plan is not cancelled, it waits, and resumes when the player pays. A player away for a month does not come back to 30 rent invoices.

**A broken plan closes.** If the invoice cannot be issued (deleted company, invalid amount), the plan does not retry forever: it is closed and `recurringEnded` fires.

---

## Phone integration

The phone-independent data layer has its own document: [PHONE.md](PHONE.md) (`getPhoneData`, `getPhoneSummary`, `payAsPlayer` and the `aty_billing:phone` event).

---

## Target integration

With `Config.Target.enabled` on, looking at a player shows a **"Bill Player"** option that opens billing with that player already selected. ox_target and qb-target are supported; aty_lib reports which one is installed, and with no target script this layer is skipped silently (the command and the key keep working).

The option is only shown to a player who may issue invoices (`Config.Permissions.personalForEveryone` or a society permission). That is a visibility decision only; the real permission is checked again on the server when the invoice is sent.

To open the interface from your own script, use the client exports:

```lua
exports['aty_billing']:open()                                            -- the menu
exports['aty_billing']:open({ view = 'create', billTarget = serverId })  -- new invoice, receiver selected
exports['aty_billing']:quickBill({ target = serverId })                  -- the quick invoice panel
exports['aty_billing']:close()
exports['aty_billing']:isOpen()                                          --> boolean
```
