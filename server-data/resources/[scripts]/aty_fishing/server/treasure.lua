while not modules do
    Wait(100)
end

modules.RegisterItem("treasure_chest", function(source)
    TriggerClientEvent("aty_fishing:useTreasure", source)
end)

modules.RegisterCallback("aty_fishing:openTreasure", function(source)
    if not modules.HasItem(source, "treasure_chest", 1) then return {success = false} end
    modules.RemoveItem(source, "treasure_chest", 1)

    local totalChance = 0
    for _, item in ipairs(Config.TreasureRewards) do
        totalChance = totalChance + (item.chance or 0)
    end

    if totalChance <= 0 then return { success = false } end

    -- math.random() * total, so fractional chances in the config don't error
    local rand = math.random() * totalChance
    local current = 0
    local chosen = nil

    for _, item in ipairs(Config.TreasureRewards) do
        current = current + (item.chance or 0)
        if rand <= current then
            chosen = item
            break
        end
    end

    chosen = chosen or Config.TreasureRewards[#Config.TreasureRewards]

    if chosen then
        if chosen.type == "money" then
            modules.AddMoney(source, chosen.count)
            shared.Notify(_L("found_money", chosen.count), "success", source)
        else
            modules.AddItem(source, chosen.id, chosen.count)
            local label = Items[chosen.id] and Items[chosen.id].label or chosen.id
            shared.Notify(_L("found_item", chosen.count, label), "success", source)
        end
        return { success = true }
    end
    
    return { success = false }
end)
