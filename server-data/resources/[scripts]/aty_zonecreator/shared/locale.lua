-- ─────────────────────────────────────────────────────────────────────────────
-- Localization (Lua side) — every in-game notification / kick reason / chat line.
-- The admin panel (NUI) has its own dictionaries under web/src/i18n/locales; both
-- are driven by the SAME Config.Language key so the whole resource speaks one
-- language. Add a language by copying the `en` table, translating the values and
-- keeping the %s / %d format placeholders in the same order.
--
-- Usage:  L('enter_zone', zoneLabel)   ->  "Entered zone: Sandy Docks"
-- Missing keys fall back to English, then to the raw key (so nothing ever prints
-- blank). This file loads after config.lua, before the client/server scripts.
-- ─────────────────────────────────────────────────────────────────────────────

local Locales = {}

Locales.en = {
    -- zone enter / exit (client/zones.lua)
    enter_zone = 'Entered zone: %s',
    exit_zone = 'Left zone: %s',

    -- admin effects on a player (client/effects.lua)
    healed = 'You were healed by an admin',
    frozen = 'You were frozen by an admin',
    unfrozen = 'You were unfrozen',
    removed_vehicle = 'You were removed from the vehicle',
    muted = 'You were muted by an admin',
    unmuted = 'You were unmuted',
    cloak_on = 'Cloak enabled',
    cloak_off = 'Cloak disabled',
    spectate_end = 'Spectate ended',
    spectating = 'Spectating — use the admin panel (or /zonemanager action) again to stop',
    spectate_unavailable = 'Target unavailable for spectate',

    -- drawing (client/nui.lua)
    walk_cancelled = 'Walk draw cancelled',

    -- restrictions (client/restrictions.lua, client/triggers.lua)
    vehicle_class_blocked = 'This vehicle class is not allowed in this zone',
    trigger_fired = 'Trigger fired! (%s)',

    -- save / import (server/zones.lua)
    zone_rejected = 'Zone rejected: %s',
    zone_limit = 'Zone limit reached',
    zones_imported = 'Imported %d zones',

    -- economy (server/economy.lua)
    harvest_gain = '+%d %s',
    inventory_full = 'Inventory full or item unknown',

    -- access gates (server/access.lua)
    zone_full = 'Zone "%s" is full (%d/%d)',
    toll_paid = 'Toll paid: $%d',
    rent_paid = 'Rent paid: $%d (valid until disconnect)',
    too_many_attempts = 'Too many attempts — wait 30s',
    access_granted = 'Access granted',
    wrong_code = 'Wrong code',

    -- groups / territory (server/groups.lua)
    group_rule_entered = '%s (%s) entered "%s" [group rule]',
    restricted_zone_kick = 'Restricted zone: %s',
    chat_entered = '%s entered %s',
    territory_captured = 'Territory "%s" captured by %s',
    territory_income = 'Territory income: $%d (%s)',

    -- admin actions (server/admin.lua)
    no_permission = 'You do not have permission for Zone Creator',
    requires_role = '"%s" requires %s role',
    player_offline = 'Player is no longer online',
    not_implemented = '"%s" is not implemented in-game yet',
    teleported = 'You were teleported by an admin',
    target_not_in_zone = 'Target is not inside a zone (or zone unknown)',
    zoneban_banned = '%s BANNED from zone %s',
    zoneban_unbanned = '%s unbanned from zone %s',
    zone_banned_you = 'You are banned from this zone',
    admin_message = 'Admin: %s',
    admin_warning = 'WARNING: %s',
    bulk_not_implemented = 'Bulk "%s" is not implemented in-game yet',
    bulk_notice = 'Admin notice for zone "%s"',
    bulk_cleared = 'Zone "%s" was cleared by an admin',
    bulk_done = 'Bulk %s → %d players in "%s"',
    kick_reason = 'Kicked by admin (Zone Creator)',
    ban_reason = 'Banned by admin (Zone Creator)',
    warn_default = 'Behave!',
}

Locales.tr = {
    enter_zone = 'Bölgeye girildi: %s',
    exit_zone = 'Bölgeden çıkıldı: %s',

    healed = 'Bir yetkili seni iyileştirdi',
    frozen = 'Bir yetkili seni dondurdu',
    unfrozen = 'Donman kaldırıldı',
    removed_vehicle = 'Araçtan çıkarıldın',
    muted = 'Bir yetkili seni susturdu',
    unmuted = 'Susturman kaldırıldı',
    cloak_on = 'Görünmezlik açıldı',
    cloak_off = 'Görünmezlik kapandı',
    spectate_end = 'İzleme sonlandı',
    spectating = 'İzleniyor — durdurmak için yönetici panelini (veya /zonemanager action) tekrar kullan',
    spectate_unavailable = 'Hedef izleme için uygun değil',

    walk_cancelled = 'Yürüyerek çizim iptal edildi',

    vehicle_class_blocked = 'Bu araç sınıfı bu bölgede yasak',
    trigger_fired = 'Tetikleyici çalıştı! (%s)',

    zone_rejected = 'Bölge reddedildi: %s',
    zone_limit = 'Bölge limitine ulaşıldı',
    zones_imported = '%d bölge içe aktarıldı',

    harvest_gain = '+%d %s',
    inventory_full = 'Envanter dolu ya da eşya bilinmiyor',

    zone_full = '"%s" bölgesi dolu (%d/%d)',
    toll_paid = 'Geçiş ücreti ödendi: $%d',
    rent_paid = 'Kira ödendi: $%d (çıkışa kadar geçerli)',
    too_many_attempts = 'Çok fazla deneme — 30sn bekle',
    access_granted = 'Erişim verildi',
    wrong_code = 'Yanlış kod',

    group_rule_entered = '%s (%s) "%s" bölgesine girdi [grup kuralı]',
    restricted_zone_kick = 'Yasaklı bölge: %s',
    chat_entered = '%s, %s bölgesine girdi',
    territory_captured = '"%s" bölgesi %s tarafından ele geçirildi',
    territory_income = 'Bölge geliri: $%d (%s)',

    no_permission = 'Zone Creator için yetkin yok',
    requires_role = '"%s" için %s rolü gerekli',
    player_offline = 'Oyuncu artık çevrimiçi değil',
    not_implemented = '"%s" henüz oyun içinde uygulanmadı',
    teleported = 'Bir yetkili seni ışınladı',
    target_not_in_zone = 'Hedef bir bölgede değil (ya da bölge bilinmiyor)',
    zoneban_banned = '%s, %s bölgesinden YASAKLANDI',
    zoneban_unbanned = '%s, %s bölgesindeki yasağı kaldırıldı',
    zone_banned_you = 'Bu bölgeden yasaklısın',
    admin_message = 'Yetkili: %s',
    admin_warning = 'UYARI: %s',
    bulk_not_implemented = 'Toplu "%s" henüz oyun içinde uygulanmadı',
    bulk_notice = '"%s" bölgesi için yetkili bildirimi',
    bulk_cleared = '"%s" bölgesi bir yetkili tarafından temizlendi',
    bulk_done = 'Toplu %s → %d oyuncu ("%s")',
    kick_reason = 'Yetkili tarafından atıldın (Zone Creator)',
    ban_reason = 'Yetkili tarafından yasaklandın (Zone Creator)',
    warn_default = 'Uslu dur!',
}

local lang = (Config and Config.Language) or 'en'
if not Locales[lang] then lang = 'en' end

-- L(key, ...) — localized, formatted string. Falls back en -> raw key.
function L(key, ...)
    local dict = Locales[lang]
    local str = dict[key]
    if str == nil then str = Locales.en[key] end
    if str == nil then return key end
    if select('#', ...) > 0 then
        local ok, res = pcall(string.format, str, ...)
        if ok then return res end
    end
    return str
end

-- the active language code (server passes it to the NUI in the 'open' payload)
function LocaleCode()
    return lang
end
