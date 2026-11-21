while not modules do
    Wait(100)
end

modules.RegisterCallback("aty_fishing:checkDivingEquipment", function(source)
    local hasSuit = modules.HasItem(source, "diving_suit", 1)
    local hasTank = modules.HasItem(source, "oxygen_tank", 1)
    if hasSuit and hasTank then
        modules.RemoveItem(source, "oxygen_tank", 1)
        return true
    end
    return false
end)

local DivingCooldown = {}
local DIVING_COOLDOWN_MS = 3000

modules.RegisterCallback("aty_fishing:collectDivingItem", function(source, data)
    if type(data) ~= "table" then return { success = false } end

    -- The collect animation takes 3s client-side; anything faster is spam
    local now = GetGameTimer()
    if DivingCooldown[source] and (now - DivingCooldown[source]) < DIVING_COOLDOWN_MS then
        print(("^1[aty_fishing] Anti-Cheat: %s spammed collectDivingItem^7"):format(GetPlayerName(source)))
        return { success = false }
    end
    DivingCooldown[source] = now

    local zoneData = nil
    for _, z in ipairs(Zones) do
        if z.id == data.zoneId then
            zoneData = z
            break
        end
    end

    if not zoneData or not zoneData.isDiving then
        print(("^1[aty_fishing] Anti-Cheat: %s sent invalid diving zone '%s'^7"):format(GetPlayerName(source), tostring(data.zoneId)))
        return { success = false }
    end

    -- The player has to actually be in the diving zone. This used to be a 3D distance to the
    -- first point with a 50m default radius, so on a polygon zone - or anywhere deep - a diver
    -- standing on a box was refused and told there was nothing there.
    local pCoords = GetEntityCoords(GetPlayerPed(source))
    if not ZoneContains(pCoords, zoneData) then
        print(("^1[aty_fishing] Anti-Cheat: %s collected diving loot outside zone %s^7"):format(GetPlayerName(source), zoneData.id))
        return { success = false }
    end

    -- Diving loot comes from Config.Diving.Items, not from the zone's fishing table
    local loot = Config.Diving and Config.Diving.Items
    if not loot or #loot == 0 then return { success = false } end

    local totalChance = 0
    for _, item in ipairs(loot) do
        totalChance = totalChance + (item.chance or 0)
    end

    if totalChance <= 0 then return { success = false } end

    -- math.random() * total instead of math.random(1, total): chances may be floats
    local rand = math.random() * totalChance
    local current = 0
    local chosenItem = nil

    for _, item in ipairs(loot) do
        current = current + (item.chance or 0)
        if rand <= current then
            chosenItem = item
            break
        end
    end

    chosenItem = chosenItem or loot[#loot]

    modules.AddItem(source, chosenItem.id, 1)

    local itemInfo = Items[chosenItem.id] or { label = chosenItem.label or chosenItem.id, exp = 10 }
    local expToAdd = itemInfo.exp or 10

    local bonusExp = UpdateProgress(source, chosenItem.id, data.zoneId)
    expToAdd = expToAdd + (bonusExp or 0)

    local identifier = modules.GetIdentifier(source)
    if PlayerDataCache[identifier] then
        PlayerDataCache[identifier].experience = (PlayerDataCache[identifier].experience or 0) + expToAdd
    end

    return { success = true, label = itemInfo.label or chosenItem.id, exp = expToAdd }
end)

AddEventHandler('playerDropped', function()
    DivingCooldown[source] = nil
end)
