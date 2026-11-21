-- ============================================================================
-- ATY ZONE CREATOR — examples/hooks_client.lua   (REFERENCE / DEMO)
-- ----------------------------------------------------------------------------
-- Client-side integration hooks. Each handler just NOTIFIES the local player so
-- you can SEE the hook fire; replace the body with your own logic (screen FX,
-- music, phone lock, HUD, ...).
--
-- Gated by Config.ExampleHooks — set it to false (config.lua) or delete this file
-- from fxmanifest once you have wired your own scripts.
--
-- client-type TRIGGER signature:  function(zoneId)   (runs on the entering player)
-- ============================================================================

if not Config.ExampleHooks then return end

-- ZCNotify is defined in client/zones.lua (loaded before this file).
local function notify(msg, kind)
    if ZCNotify then ZCNotify(msg, kind or 'info') end
end

-- ── TRIGGER events (wired into the demo zones) ──────────────────────────────

-- Humane Labs → On Enter (client). Screen tint / warning as you enter the lab.
AddEventHandler('aty_zones:labEntered', function(zoneId)
    notify('[HOOK] Entered the lab — mind the gas', 'error')
    -- e.g. AnimpostfxPlay('DrugsMichaelAliens', 0, true)
end)

-- Vanilla Unicorn → On Enter / On Exit (client). Start/stop music or ambience.
AddEventHandler('aty_zones:clubEntered', function(zoneId)
    notify('[HOOK] Welcome to the club 🎵', 'success')
    -- e.g. exports['xsound']:PlayUrl('club', 'https://...', 0.3, true)
end)
AddEventHandler('aty_zones:clubLeft', function(zoneId)
    notify('[HOOK] Left the club', 'info')
    -- e.g. exports['xsound']:Destroy('club')
end)

-- Pillbox Hospital → On Enter (client). Safe-zone / heal-station feedback.
AddEventHandler('aty_zones:hospitalEntered', function(zoneId)
    notify('[HOOK] Hospital safe zone — you are being healed', 'success')
end)

-- ── FIRED events (always emitted — no zone field needed) ────────────────────

-- Generic enter / exit for EVERY zone (great for a custom HUD label).
AddEventHandler('aty_zonecreator:client:enteredZone', function(id, label)
    if Config.Debug then print(('[HOOK] entered %s (%s)'):format(label or '', id)) end
end)
AddEventHandler('aty_zonecreator:client:leftZone', function(id, label)
    if Config.Debug then print(('[HOOK] left %s (%s)'):format(label or '', id)) end
end)

-- Phone got restricted/unrestricted by a zone (Allow → Phone off).
AddEventHandler('aty_zonecreator:client:phoneRestricted', function(locked)
    if Config.Debug then print('[HOOK] phone restricted =', locked) end
    -- e.g. exports['lb-phone']:SetDisabled(locked)   (or use Config.Integrations.onPhoneLock)
end)
