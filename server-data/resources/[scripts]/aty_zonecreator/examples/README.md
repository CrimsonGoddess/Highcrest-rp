# Zone Creator — hook örnekleri

Bu klasördeki iki dosya, gönderilen **demo bölgelere** bağlanmış tüm hook noktalarını
çalışır halde gösterir. Her handler sadece oyuncuya bir **bildirim** gönderir — hook'un
tetiklendiğini oyun içinde görürsün. Kendi mantığını yazmak için her handler'ın içini
değiştir (item ver, heist başlat, kapı senkronla, gelir öde, banla, ...).

- `hooks_server.lua` — sunucu tarafı handler'lar
- `hooks_client.lua` — istemci tarafı handler'lar (giren oyuncunun ekranında)

Hepsi `Config.ExampleHooks` (config.lua) ile açılıp kapanır. Kendi scriptlerini
bağladıktan sonra **`Config.ExampleHooks = false`** yap ya da bu iki dosyayı
fxmanifest'ten çıkar.

> Bölgelerin **konumlarını** panelden istediğin gibi taşıyabilirsin — hook alanları
> (event adları) bölgeyle birlikte kalır. Yeni bir bölgeye de aynı event adını
> yazman yeterli.

## Bölge → hook eşlemesi

| Bölge | Hook alanı (panel) | Event | Taraf | Handler'ın yaptığı (örnek) |
|---|---|---|---|---|
| **Fort Zancudo** | On Enter | `aty_zones:militaryAlert` | server `(src, zoneId)` | Askeri alarm/dispatch. Ayrıca **Keycard** = `military_id` |
| **Humane Labs** | On Enter | `aty_zones:labEntered` | client `(zoneId)` | Ekran efekti / uyarı. Zaten **Keycard + Şifre** açık |
| **Humane Labs** | While Inside (10sn) | `aty_zones:labGasTick` | server `(src, zoneId)` | Periyodik gaz/radyasyon hasarı |
| **Balla's** | On Enter | `aty_zones:gangTerritoryEntered` | server `(src, zoneId)` | `GetTerritoryOwner` export'u + turf mantığı. **Ele geçirilebilir + gelir + bildirim** açık |
| **Vanilla Unicorn** | On Enter / On Exit | `aty_zones:clubEntered` / `aty_zones:clubLeft` | client `(zoneId)` | Müzik/ambient başlat–durdur |
| **Sandy Shores** | On Enter | `aty_zones:storeEntered` | server `(src, zoneId)` | Market soygunu işaretle |
| **Sandy Shores** | On Weapon Fire | `aty_zones:gunshotAlert` | server `(src, zoneId)` | Silah sesi ihbarı (5sn aralıkla) |
| **Sandy Shores** | On Vehicle Enter | `aty_zones:getawayVehicle` | server `(src, zoneId)` | Kaçış aracı tespiti |
| **Pillbox Hospital** | On Enter | `aty_zones:hospitalEntered` | client `(zoneId)` | Güvenli bölge / iyileştirme geri bildirimi. **Safe Zone + Heal** açık |
| **Pillbox Hospital** | On Death | `aty_zones:zoneDeath` | server `(src, zoneId)` | **Ölünce otomatik revive** — qb/esx ambulancejob örneği handler içinde |
| **💀 The Purge Arena** | On Death | `aty_zones:zoneDeath` | server `(src, zoneId)` | Arena içi ölümde otomatik respawn |

## Durum (state) trigger'ları

Triggers bölümündeki **On Death / On Vehicle Enter / On Vehicle Exit / On Weapon Fire**
alanları, bölge İÇİNDEYKEN oyuncunun durumu değişince çalışır. Tespit istemcidedir ama
karar sunucudadır: sunucu kendi takibiyle oyuncunun gerçekten içeride olduğunu, bölgede o
trigger'ın tanımlı olduğunu, koşulları (item/meslek) ve spam penceresini doğrular
(ölümde ped'in gerçekten ölü olduğu da kontrol edilir). Cooldown'lar: ölüm 2sn,
araç 1sn, silah 5sn. İmzalar diğer trigger'larla aynı: server `(src, zoneId)`,
client `(zoneId)`.

## Her zaman yayılan event'ler (bölge alanı gerektirmez)

| Event | Taraf | İmza | Ne zaman |
|---|---|---|---|
| `aty_zonecreator:zoneEntered` | server | `(src, zoneId)` | Herhangi bir bölgeye girişte |
| `aty_zonecreator:zoneExited` | server | `(src, zoneId, label)` | Herhangi bir bölgeden çıkışta |
| `aty_zonecreator:robberyZoneEntered` | server | `(src, zoneId, cops)` | Economy → **Robbery Zone** açık bölgeye girişte (Sandy Shores) |
| `aty_zonecreator:adminBanRequested` | server | `(src, targetId)` | Panelde yetkili **Ban** bastığında |
| `aty_zonecreator:client:enteredZone` | client | `(id, label)` | Girişte (giren oyuncu) |
| `aty_zonecreator:client:leftZone` | client | `(id, label)` | Çıkışta |
| `aty_zonecreator:client:phoneRestricted` | client | `(locked)` | Allow → Phone kapalı bir bölgede |

## Export'lar (durum sorgulama)

**Server**
```lua
exports['aty_zonecreator']:IsPlayerInZone(src, zoneId)   -- bool
exports['aty_zonecreator']:GetPlayersInZone(zoneId)      -- { src, ... }
exports['aty_zonecreator']:GetTerritoryOwner(zoneId)     -- çete adı | nil
exports['aty_zonecreator']:IsRobberyZone(zoneId)         -- bool
```
**Client**
```lua
exports['aty_zonecreator']:IsInZone(zoneId)              -- bool
exports['aty_zonecreator']:GetCurrentZones()             -- içinde olunan bölgeler
exports['aty_zonecreator']:SetPhoneRestricted(true)      -- + SetInventoryRestricted / SetVoiceRestricted
```

## Config geri-çağırma hook'ları (config.lua → `Config.Integrations`)

```lua
Config.Integrations = {
    onPhoneLock       = function(locked) exports['lb-phone']:SetDisabled(locked) end,
    onWeatherOverride = function(taking) exports['cd_easytime']:PauseSync(taking) end,
}
```

## Kendi event'in için

Event adı **`Config.TriggerPrefixes`** listesindeki bir önekle başlamalı
(varsayılan: `aty_zonecreator:`, `aty_zones:`). Kendi önekini eklemek için
`config.lua → Config.TriggerPrefixes`'e örn. `'my-script:'` ekle, sonra panelde
o bölgeye `my-script:whatever` yaz ve kendi resource'unda dinle.
