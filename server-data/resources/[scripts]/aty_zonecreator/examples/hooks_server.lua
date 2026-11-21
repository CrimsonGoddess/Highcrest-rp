-- ============================================================================
-- ATY ZONE CREATOR — examples/hooks_server.lua   (REFERENCE / DEMO)
-- ----------------------------------------------------------------------------
-- Server-side integration hooks. Every handler here just NOTIFIES the player so
-- you can SEE the hook fire in-game; replace the body of each with your own logic
-- (give items, start a heist, sync a door, pay income, ban, ...).
--
-- Gated by Config.ExampleHooks — set it to false (config.lua) or delete this file
-- from fxmanifest once you have wired your own scripts.
--
-- Two kinds of hooks are shown:
--   A) TRIGGER events   — the "On Enter/Exit/While Inside" fields on a zone. Their
--      names must start with a Config.TriggerPrefixes entry (here: 'aty_zones:').
--      server-type signature:  function(src, zoneId)
--   B) FIRED events     — always emitted by the resource (no zone config needed).
-- ============================================================================

if not Config.ExampleHooks then return end

-- Bridge is defined in server/framework.lua (loaded before this file).
local function notify(src, msg, kind)
    if Bridge and Bridge.notify then Bridge.notify(src, msg, kind or 'info') end
end

-- ── A) TRIGGER events (wired into the demo zones) ───────────────────────────

-- Fort Zancudo → On Enter (server). Fire your dispatch / military alert here.
AddEventHandler('aty_zones:militaryAlert', function(src, zoneId)
    notify(src, ('[HOOK] Military alert: %s entered %s'):format(GetPlayerName(src) or src, zoneId), 'error')
    -- e.g. TriggerEvent('cd_dispatch:AddNotification', { ... })
end)

-- Humane Labs → While Inside tick (server, every 10s). Apply gas/radiation damage.
AddEventHandler('aty_zones:labGasTick', function(src, zoneId)
    notify(src, '[HOOK] Toxic gas — you take damage while inside the lab', 'error')
    -- real effect example:
    -- local ped = GetPlayerPed(src)
    -- SetEntityHealth(ped, math.max(0, GetEntityHealth(ped) - 8))
end)

-- Balla's → On Enter (server). Use the territory-owner export for gang logic.
AddEventHandler('aty_zones:gangTerritoryEntered', function(src, zoneId)
    local owner = exports[GetCurrentResourceName()]:GetTerritoryOwner(zoneId)
    notify(src, ('[HOOK] You stepped into %s territory'):format(owner or 'gang'), 'error')
    -- e.g. alert the owning gang, start a turf-war timer, ...
end)

-- Sandy Shores → On Enter (server). Flag/start a store robbery.
AddEventHandler('aty_zones:storeEntered', function(src, zoneId)
    notify(src, '[HOOK] Store zone — robbery available here', 'info')
    -- e.g. exports['my-robbery']:MarkRobbable(src, zoneId)
end)

-- ── A2) STATE trigger events (On Death / On Vehicle / On Weapon Fire) ───────

-- Pillbox & Purge Arena → On Death (server). THE auto-revive use case: the player
-- died inside the zone -> revive/respawn them automatically.
AddEventHandler('aty_zones:zoneDeath', function(src, zoneId)
    notify(src, '[HOOK] You died in a revive zone — auto-reviving', 'info')
    -- qb-ambulancejob example:
    -- TriggerClientEvent('hospital:client:Revive', src)
    -- ESX ambulancejob example:
    -- TriggerClientEvent('esx_ambulancejob:revive', src)
end)

-- Sandy Shores → On Weapon Fire (server, 5s throttle). Gunshot alert for police.
AddEventHandler('aty_zones:gunshotAlert', function(src, zoneId)
    notify(src, '[HOOK] Shots fired — police have been alerted', 'error')
    -- e.g. TriggerEvent('dispatch:shotsFired', src, zoneId)
end)

-- Sandy Shores → On Vehicle Enter (server). Getaway-vehicle detection.
AddEventHandler('aty_zones:getawayVehicle', function(src, zoneId)
    notify(src, '[HOOK] Getaway vehicle detected in the robbery zone', 'info')
end)

-- ── B) FIRED events (always emitted — no zone field needed) ─────────────────

-- Robbery flag (Economy → Robbery Zone on Sandy Shores). cops = online police.
AddEventHandler('aty_zonecreator:robberyZoneEntered', function(src, zoneId, cops)
    notify(src, ('[HOOK] Robbery entered (%d cops online)'):format(cops or 0),
        (cops or 0) > 0 and 'error' or 'success')
    -- e.g. if cops >= 2 then exports['my-robbery']:Begin(src, zoneId) end
end)

-- Generic enter / exit for EVERY zone (use for MDT/dispatch/logging).
AddEventHandler('aty_zonecreator:zoneEntered', function(src, zoneId)
    if Config.Debug then print(('[HOOK] %s entered zone %s'):format(src, zoneId)) end
end)
AddEventHandler('aty_zonecreator:zoneExited', function(src, zoneId, label)
    if Config.Debug then print(('[HOOK] %s left zone %s (%s)'):format(src, zoneId, label or '')) end
end)

-- Admin pressed "Ban" in the panel — wire your own permanent-ban system here.
AddEventHandler('aty_zonecreator:adminBanRequested', function(src, targetId)
    if Config.Debug then print(('[HOOK] admin %s requested ban of %s'):format(src, targetId)) end
    -- e.g. exports['my-bans']:BanPlayer(targetId, 'Zone Creator', src)
end)
