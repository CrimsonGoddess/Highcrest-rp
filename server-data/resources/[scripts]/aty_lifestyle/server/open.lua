--[[
    Owner hooks (escrow-ignored). Change these to fit your server; keep the return types.
]]
Open = {}

--- Drunk level 0..1 of a player (available to minigames). Hook your alcohol script here.
function Open.DrunkLevel(src)
    local state = Player(src).state
    local v = state and (state.drunk or state.drunkLevel)
    v = tonumber(v)
    if not v then return 0 end
    if v > 1 then v = v / 100 end
    return math.max(0, math.min(1, v))
end

--- May this player use the app item / command? (e.g. block while handcuffed)
function Open.CanOpenApp(src)
    return true
end

--- Called when a player gets a muscle strain. Hook a medical script here (e.g. add an injury).
function Open.OnStrain(src, minutes)
end

--- Is this player a medic who may cure strains with the export / command?
function Open.IsMedic(src)
    local job = LS.Bridge.Job(src)
    return job ~= nil and (job.name == 'ambulance' or job.name == 'doctor') and job.onDuty ~= false
end

--- Extra check before a player can start any activity (return false, reason to block).
function Open.CanStartActivity(src, kind)
    return true
end

-- Public exports (kept here, outside the escrow, so you can read them)

--- Export for medic / ambulance scripts (server): exports.aty_lifestyle:CureStrain(medicSrc, targetSrc)
--- -> ok, reason. Same checks as the command (medic job or admin, within 4 m); medicSrc 0 skips them.
exports('CureStrain', function(medic, target)
    return LS.CureStrainBy(tonumber(medic) or -1, tonumber(target) or -1)
end)
