# velthir_tatto — Velthir Ink

Tattoo artist job + custom tattoo studio for FiveM. Every decision (price, permission, distance, payment, saving) is made on the server; the client only sends requests and draws.

## Requirements

- **aty_lib** (required) and a database driver it supports: oxmysql, ghmattimysql or mysql-async
- OneSync
- Framework: QB-Core, Qbox or ESX — detected by aty_lib. Without a framework it runs standalone (no payments).
- Optional: **ox_lib** (TextUI prompts) or a target script (ox_target / qb-target) — see `Config.Interaction`
- Optional: `aty_clothing` (clothes are saved / restored through it and `/refreshskin` runs after a tattoo)

## Installation

1. Put the folder in `resources/` and add to `server.cfg`, **after** aty_lib, your database driver and framework:
   ```
   ensure velthir_tatto
   add_ace group.admin velthir_tatto.admin allow
   ```
2. Tables are created on first start (`sql/install.sql` for manual setup).
3. Add the job:
   - ESX: commented lines at the bottom of `sql/install.sql`
   - QB-Core / Qbox (`jobs.lua`):
     ```lua
     tattoo = {
         label = 'Tattoo Studio', defaultDuty = false, offDutyPay = false,
         grades = {
             ['0'] = { name = 'Apprentice', payment = 150 },
             ['1'] = { name = 'Artist', payment = 250 },
             ['2'] = { name = 'Senior Artist', payment = 350 },
             ['3'] = { name = 'Studio Owner', isboss = true, payment = 500 },
         },
     },
     ```
4. Tablet item (optional, `Config.Tablet.Mode`): `install/items_aty.lua`, `items_ox.lua`, `items_qb.lua` or `items_esx.sql`; icon `install/images/tattoo_tablet.png`.
5. `shared/config.lua`: studios, prices, commission, rounds, language (`Config.Locale`). `server/sv_config.lua`: Discord webhook.
6. **Players must reconnect once** — the overlay XML for custom tattoos only loads on connect.

## Flow

1. **Catalog (customer):** **E** at the studio's catalog point. The character stays visible:
   - **Body map:** click a zone (or `1-6`). Shows how many tattoos each zone has and what you wear. Hair fade and laser removal start here.
   - **Side list:** browse with `↑ ↓`; the focused tattoo is **previewed on you instantly**. `Enter` / double click adds it to the cart, `←` back to zones, `C` opens the cart. Darkness (percent) and henna at the bottom.
   - **Camera bar:** rotate, zoom, "Undress". Drag empty space to rotate.
2. **Artist in the studio → Call an artist.** The order is queued; it can be edited or cancelled until an artist takes it. No payment yet.
   **No artist → Buy now** (self service, price × `Config.SelfService.Multiplier`, no chair / minigame, no removal). The kiosk switches by itself when an artist arrives or leaves.
3. **Artist:** `[E] Take order` at the kiosk or next to the customer, then `[E] Start tattooing`. Same from the `/tattoo` panel.
4. **Chair + rounds:** the customer lies down, the artist sits next to them; every line is worked in minigame rounds and the tattoo gets more visible each round.
5. **Done:** payment is taken (artist gets their grade's commission, the rest goes to the society), the tattoo is saved. For `Config.Orders.ReopenSeconds` the customer can `[E] Back to catalog` inside the studio.

Face-to-face sessions (custom canvas design, removal, discount / markup) run from the panel: **Face-to-face session**.

## Own image (custom tattoo at the kiosk)

The customer presses **My own image**, picks a zone and the editor opens (only with an artist in the studio).

- Paste an image link, **Load**. The **server** downloads it (PNG / JPG / GIF / WEBP, max 3 MB) from the hosts in `Config.CustomInk.AllowedHosts` only (imgur, Discord CDN, ibb, postimg, gyazo by default). IP addresses, localhost, credentials, ports other than 80 / 443 and redirects are refused.
- The editing area is the zone's **real UV map** (measured in game): direction buttons (Front / Back / Outer / Inner, head: Face / sides / Back) place the image; guides show shoulder, chest, elbow, knee…; hidden areas are dimmed. Images are pre-distorted for the zone's aspect and wrap around arms, legs and the head.
- **Free transform:** corner = proportional scale (Shift: free), edge = stretch, yellow dot = rotate (Shift: 15° steps), drag to move. Size / width / height sliders, **Fit**, **Cover**, **Whole arm / leg / All around** for full sleeves from one image.
- **Ink** turns the image into a black tattoo (threshold), **Color** keeps colors (white background can be removed). The result shows live on the character; **Grid (on character)** prints a labelled grid on the body.
- **Layers:** a new image is added ON TOP of an existing custom tattoo. Each image is a separate named tattoo (max 24 chars), up to 3 per zone per order. **My tattoos** lists them by name; each can be laser-removed on its own.
- **Storage:** 512×512 PNG in `velthir_tatto_atlas`, independent of the link. The original download and link are archived in `velthir_tatto_sources` (moderation).
- The order reaches the artist with the image (**View image**); they can decline it. PNGs are also posted to the moderation webhook.

**Buying a studio** (`job_owner` / `owner`): an unowned studio's kiosk shows **Buy this studio** (press twice to confirm). The owner manages it from `/tattoo` → Business.

**Artist designs (Add-on):** artists prepare designs in the panel's **My designs** tab with the same editor (`velthir_tatto_addons`, `Config.Addons`). Customers see the newest ones at the kiosk under **Artist designs** with the artist's name, preview them on themselves and add them to the cart at the zone's custom price.

## Studio panel (`/tattoo`)

| Tab | Content |
|---|---|
| Orders | New orders (queue), yours, other artists' jobs. Take / decline / release / cancel / start. |
| Team | Online artists: grade, commission, studio, status. |
| History | Your recent jobs and amounts. |
| Business (boss / owner) | Today / 7-day revenue, **price margin** (slider with example), **society cash** or **studio safe** (balance, deposit, withdraw). Bought studios: **staff** (hire by player id, commission, fire) and **sell studio**. |

## Configuration

| Setting | What |
|---|---|
| `Config.Job` | Jobs, grades: label, **commission**, **custom design**, **laser removal**, **boss**. |
| `Config.Business` | Margin range, cash moves. Margin is stored per studio and applies to every price. An order keeps the price the customer agreed to. |
| `Config.Business.Access` | Who runs the studios: `job` (job holders work, boss grade manages, revenue to the job society), `job_owner` (a job holder buys the studio; owner + hired staff with the job work there), `owner` (anyone buys; owner + hired staff, no job needed). Bought studios keep their revenue in their own safe. `Ownership`: price, sell back, staff limit, commissions. |
| `Config.Society` | Society account: `auto` (Renewed-Banking, qb-banking, qb-management, esx_addonaccount) or your own functions. |
| `Config.Prices` | Catalog / custom / removal / fade prices, darkness step, henna multiplier. |
| `Config.Catalog` | Max darkness layers, max tattoos, blacklist, **Restricted** (job / person only tattoos). |
| `Config.CustomInk` | Own images: download limits, **AllowedHosts**, zone UV map. |
| `Config.Work` | Rounds per zone, minimum round time, minigame (trace / needle). |
| `Config.Map` / `Config.StudioPresets` | Studio sets. `'mxc'` = 6 ready studios for the MXC tattoo map; add your own under `custom`. A studio row can have `job = 'name'` (only that job works there, revenue to its society). |
| `Config.Interaction` | How the catalog / artist prompts open: `textui` (ox_lib), `helptext`, `drawtext3d` or `target` (ox_target / qb-target / aty_interactions via aty_lib). |
| `Config.Undress` | Clothes used while undressed. **Set drawables that exist on your server.** |
| `Config.UI` | Theme (`studio`, `parlor`, `ox`, `ember`, `jade`, `violet`, `mono`), kiosk side. |
| `Config.Tablet` | Open the panel by command, item or both; tablet prop. |
| `Config.Locale` | `en`, `tr`, `de`, `fr`, `es`, `pt-BR`, `pl`. Game texts: `shared/locale.lua` + `locales/*.lua`; UI: `html/lang.js` + `html/locales/*.js`. |
| `server/sv_config.lua` | Discord webhook, moderation webhook, optional `CommissionBoost(src, amount)` hook. |

**Darkness:** the game has no tattoo opacity; darkness is the same decoration stacked. The UI percent is rounded to `Config.Catalog.MaxOpacity` (5) layers; the price grows per layer (`Config.Prices.OpacityStep`).

**Henna:** temporary; removed automatically after `Config.Henna.Days`.

## Commands

| Command | Who | What |
|---|---|---|
| `/tattoo` | artist | Studio panel / tablet (also **G** at the kiosk — rebindable under Settings > Key Bindings > FiveM —, **E** at a studio row's `panel` point, or the target option) |
| `/tattoomachine` | artist | Take / put away the tattoo machine |
| `/tattooadmin inspect\|wipe <id> [zone\|catalog\|all]` | admin | Inspect / wipe a player's tattoos |
| `/tattooadmin owner <studio id> <player id\|clear>` | admin | Give a studio to a player / clear its owner (`job_owner` / `owner` modes) |
| `/tattoopos` | admin | Studio point tool: `id <name>`, `center [radius]`, `kiosk`, `chair [lay\|tattoo\|scenario]`, `stool`, `dump`, `reset` |
| `/tattooseat` | admin | Prints where you stand as a chair / stool row |
| `/tattoophoto [test\|missing\|all\|sides] [zone]` | admin | Shoots catalog preview images in game; `/tattoophotostop` stops. Console: `tattoophoto <player id> ...`. Then `refresh` + `restart velthir_tatto`. |

Admins (`velthir_tatto.admin` ACE, or the framework admin group) can take their own order to test alone: no money is taken or paid.

## Security

- Prices are calculated on the server; client prices are never used. Orders keep the agreed price.
- Permission (job / grade / studio, studio job), distance (OneSync coordinates), session and order ownership, minimum round time.
- Completing a job is locked: one payment per job, even with repeated requests or a disconnect mid-save.
- Payment → save; if saving fails the money is refunded and new images are deleted. An unfinished session takes no money.
- Pure Lua PNG validator (signature, IHDR, exact 512×512, chunks, CRC). Image downloads limited to allowed hosts, no redirects.
- Rate limits on callbacks, reloads, uploads, orders and client error reports.

## Performance

- Idle server cost is zero: no polling loops. Session / order timeout watchers run only while sessions / orders exist; logout and job changes arrive as framework events; identity lookups are cached (dropped on job / duty / logout events).
- Idle client cost is near zero; the tattoo machine loop sleeps until someone holds a machine (state bag), remote tattoo streaming skips work when nobody nearby has custom tattoos.
- Custom tattoo textures go to nearby players only (`Config.Ink.RenderDistance`), as latent events, cached on the client.
- Decorations are re-applied only when another script really removed them; repeated mismatches back off.
- Large callback replies go as latent events; database log tables are indexed.

## Technical notes

- **Catalog tattoos** are the game's own decorations; the game syncs them.
- **Custom tattoos:** every player with one gets a slot (default 64). `stream/vtink_<slot>_<zone>.ytd` holds a transparent texture that is redirected on every client to a runtime texture with that player's PNG (`AddReplaceTexture`). To change the slot count: `python3 tools/build_assets.py --slots 32` and `Config.Ink.Slots = 32`.
- Clothes are saved during a session (aty_clothing if present, otherwise natively) and restored afterwards, also after a resource restart.
- If another script clears decorations, they are put back within 2 s. Manually: `exports.velthir_tatto:Reapply()` or `TriggerEvent('velthir_tatto:client:reapply')`.

### Server exports

```lua
exports.velthir_tatto:GetTattoos(src)                      -- { catalog = {...}, ink = {...} }
exports.velthir_tatto:AddCatalogTattoo(src, id, opacity, hennaDays)
exports.velthir_tatto:FindCatalogId('MP_Bea_M_Back_000')
exports.velthir_tatto:ClearTattoos(src)
exports.velthir_tatto:IsInSession(src)
-- event: AddEventHandler('velthir_tatto:server:tattooed', function(customer, artist, total, cart) end)
```

### Files

```
shared/   config, locale, util, catalog          locales/  extra game languages
server/   bridge, db, png, callback, log, ink, players, session, ownership, orders, business, tool, thumbs, main, sv_config
client/   bridge, ink (render), camera, appearance (clothes, chair, anims), tool, photos, studios, session (NUI)
html/     index.html, kiosk.js, app.js, editor.js, ownink.js, trace.js, capture.js, buzz.js, ui.js, lang.js, locales/, thumbs/, fonts/
data/     catalog.json, velthir_ink_overlays.xml
stream/   384 placeholder .ytd (tools/build_assets.py)
```

Fonts are distributed under the SIL Open Font License (`html/fonts/*/LICENSE`).
