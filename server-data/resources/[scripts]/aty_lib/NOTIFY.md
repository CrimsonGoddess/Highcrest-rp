# aty_lib notifications

aty_lib draws the notifications of every aty_* script. They carry the aty_billing look and stack
when the same message repeats. Settings live in `config.lua` → `Config.Notify`.

## Client

```lua
exports.aty_lib:Notify('Saved', 'success')            -- text, type, [duration ms]
exports.aty_lib:Notify('Not enough money', 'error', 3000)

exports.aty_lib:Notify({
    title = 'Invoice paid',
    message = 'INV-2041 · $1,250 was taken from your bank',
    type = 'success',
    icon = 'receipt',
})

local id = exports.aty_lib:Notify({ title = 'Uploading', message = 'Screenshot', progress = 0, persistent = true, icon = 'camera' })
exports.aty_lib:UpdateNotify(id, { progress = 60 })
exports.aty_lib:UpdateNotify(id, { progress = 100, type = 'success', title = 'Uploaded', duration = 3000 })
exports.aty_lib:RemoveNotify(id)
exports.aty_lib:ClearNotify()       -- this script's notifications
exports.aty_lib:ClearNotify(true)   -- all of them
```

## Server

```lua
exports.aty_lib:Notify(source, 'Saved', 'success')
exports.aty_lib:Notify(source, { title = 'Garage', message = 'Vehicle stored', type = 'success' })
exports.aty_lib:Notify(-1, { title = 'Announcement', message = 'Restart in 5 minutes', type = 'accent' })  -- everyone
exports.aty_lib:Notify({ 3, 7, 12 }, 'Crew ready', 'info')                                                  -- a list

local id = exports.aty_lib:Notify(source, { message = 'Processing', progress = true, persistent = true })
exports.aty_lib:UpdateNotify(source, id, { message = 'Done', progress = 100, type = 'success', duration = 3000 })
exports.aty_lib:RemoveNotify(source, id)
```

Source `0` (the console) prints the text instead.

## Older calls

`exports.aty_lib:getShared().Notify(msg, type, source)` and `exports.aty_lib:getModules().ShowNotification(text)`
show the same notification. `msg` may be a string or the table above.

## Fields

| Field | Meaning |
|---|---|
| `title` | Bold first line. Optional; without it the message is the headline. |
| `message` | Body text. Also read from `description`, `desc`, `msg`, `text`, `content`. |
| `type` | `success`, `error`, `warning`, `info`, `accent`. Also understood: `inform`, `primary`, `warn`, `danger`, `ok`, `bad`, `gain`, `achievement`, `reward`, `announcement`, `system`, `police`, `medical`, `dispatch`, `job`, `mission`, `objective` (some bring their own icon). Also read from `kind`, `style`, `status`. |
| `duration` | Milliseconds (1000–60000, default `Config.Notify.Duration`). `0` keeps it until removed. Also read from `length`, `time`, `timeout`. |
| `persistent` | `true` = stays until `RemoveNotify` (or until the script that showed it stops). |
| `icon` | An ATY UI kit icon name (see below) or `false` for none. Default: the type's icon. |
| `image` | Picture instead of the icon (`nui://…`, `https://…`, `data:image/…`), e.g. an item image. Falls back to the icon if it fails to load. |
| `color` | `'#rrggbb'`: overrides the tone of the icon tile, countdown line and progress bar. |
| `position` | `top-right` (default), `top-left`, `top-center`, `bottom-right`, `bottom-left`, `bottom-center`, `center-right`, `center-left` (`top` / `bottom` work too). |
| `progress` | `0`–`100` shows a progress bar; `true` shows a busy sweep. Change it with `UpdateNotify`. |
| `sound` | `false` = silent; `{ 'NAME', 'SOUNDSET' }` = this frontend sound instead of the type's. |
| `dedupe` | `false` = never stack this one onto an identical card. |
| `id` | Your own id. Sending the same id again: unchanged content counts as a repeat (×2), changed content replaces the card. |

Text may contain GTA colour codes: `~r~ ~g~ ~b~ ~y~ ~o~ ~p~ ~q~ ~c~ ~m~` colours, `~h~` bold, `~s~` reset, `~n~` new line.
HTML is shown as text.

## Stacking

A notification identical to one still on screen (same type, title, message, icon and position) does not add a card:
the card's counter goes up (×2, ×3 … 99+), it pulses and its countdown starts over. This works across scripts.
Progress notifications are never stacked.

## Icons

bell, briefcase, calendar, camera, card, cash, chart, check, check-circle, chevron, chevron-left, chevron-right,
clock, close, copy, edit, export, eye, eye-off, gauge, grid, import, info, key, layers, list, lock, minus, more,
percent, pin, plus, power, receipt, refresh, search, shield, sliders, store, swap, tag, trash, trend-up, trend-down,
user, users, avatar, wallet, warn, x-circle, zone, sort, star, heart, heart-filled, flag, car, road, fuel, engine,
door, rotate, cart, dollar, hand-coins, truck, gavel, cube, settings, code, palette, wrench, lightbulb, link, grip,
folder, undo.

Short names also work: `success`, `error`, `warning`, `money`, `bank`, `vehicle`, `garage`, `repair`, `trophy`,
`home`, `delivery`, `police`, `package`, …

## From a NUI page

The notification layer belongs to aty_lib's page, so a script's own UI does not draw toasts. It posts to its own
NUI callback, which hands the toast to aty_lib:

```lua
RegisterNUICallback('notify', function(data, cb)
    cb('ok')
    exports.aty_lib:Notify({ title = data.title, message = data.message, type = data.type, duration = data.duration })
end)
```

## Config.Notify

| Key | Default | |
|---|---|---|
| `Provider` | `'aty'` | `'auto'` hands notifications to okokNotify / infinity-notify / ox_lib / t-notify / aty_uikitv2 / qb-core / es_extended instead (plain text). |
| `Position` | `'top-right'` | Where notifications without a `position` go. |
| `Duration` | `5000` | Default duration in ms. |
| `MaxVisible` | `5` | Per position. The oldest timed card makes room first. |
| `Accent` | `'#16f7ef'` | Colour of `accent` notifications. |
| `HideInPauseMenu` | `true` | Fade out while the pause menu is open; the countdown waits. |
| `Sound` | `true` | One frontend sound per notification (at most one per 150 ms). |
| `Sounds` | per type | `{ 'NAME', 'SOUNDSET' }` for success, error, warning, info, accent. |
