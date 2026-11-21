modules = nil
shared = nil
Utils = nil

while not modules or (modules and not next(modules)) do
    modules = exports["aty_lib"]:getModules()
    shared = exports["aty_lib"]:getShared()
    Utils = exports["aty_lib"]:getUtils()
    Wait(1000)
end

PlayerDataCache = {}
IdentifierToSource = {}
RentedBoats = {}
Zones = {}

-- Load Zones into memory
local function ReadZonesFile()
    local file = LoadResourceFile(GetCurrentResourceName(), 'shared/zones.json')
    if not file then return {} end
    local parsed = json.decode(file)
    return parsed or {}
end

Zones = ReadZonesFile()

-- The file on disk, this server's in-memory Zones and every client's copy have to
-- move together. They used to be updated in two places out of three: a zone created
-- in the zone creator was written and sent to the clients, but Zones was left holding
-- what was read at boot, so every server-side check ("can I fish here", diving loot,
-- catch validation) still rejected the new zone until the resource was restarted.
-- A fishing zone with no fish listed is a trap: it saves, shows on the map, lets players
-- cast, and then never gives them anything. Say so in the console where an admin will see it.
local function AuditZones(zones)
    for _, z in ipairs(zones) do
        if not z.isDiving and (type(z.items) ~= 'table' or #z.items == 0) then
            print(("^3[aty_fishing] Zone '%s' (%s) has no fish listed, so nothing can be caught there. Open /%s, edit the zone and pick its fish.^7")
                :format(tostring(z.name), tostring(z.id), (Config.ZoneCreatorMenu and Config.ZoneCreatorMenu.command) or 'zonecreator'))
        end
    end
end

AuditZones(Zones)

local function PublishZones(zones)
    SaveResourceFile(GetCurrentResourceName(), 'shared/zones.json', json.encode(zones, { indent = true }))
    Zones = zones
    AuditZones(zones)
    TriggerClientEvent("aty_fishing:refreshZones", -1, zones)
end

-- Adds the dailyStats column on servers installed before the daily limit system.
-- aty_lib resolves its SQL driver asynchronously and ExecuteSql just aborts (and
-- returns nil) until then, so this has to wait for the driver first — otherwise
-- both queries are silently dropped and the migration reports a false success.
CreateThread(function()
    local waited = 0
    while not Utils.SQLScript and waited < 60000 do
        Wait(500)
        waited = waited + 500
    end

    if not Utils.SQLScript then
        print("^1[aty_fishing] No SQL driver detected after 60s; dailyStats migration skipped.^7")
        return
    end

    -- A fresh install used to depend on data.sql having been imported by hand. When it was not,
    -- the table did not exist, no player data could be loaded and nobody could fish, while the
    -- console only said the dailyStats migration was skipped. The statement is the one in data.sql
    -- and is a no-op on a server that already has the table.
    local created = modules.ExecuteSql([[
        CREATE TABLE IF NOT EXISTS `aty_fishing` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `identifier` varchar(255) NOT NULL,
            `name` varchar(255) NOT NULL,
            `experience` int(11) NOT NULL,
            `playerLevel` int(11) NOT NULL,
            `tasks` longtext NOT NULL,
            `dailyStats` longtext DEFAULT NULL,
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]], {})
    if created == nil then
        print("^1[aty_fishing] Could not create the aty_fishing table. Import data.sql into your database by hand; until then player progress cannot be loaded.^7")
        return
    end

    -- nil means the query itself failed; an empty table means the column is absent
    local col = modules.ExecuteSql("SHOW COLUMNS FROM `aty_fishing` LIKE 'dailyStats'", {})
    if col == nil then
        print("^1[aty_fishing] Could not read the aty_fishing schema; dailyStats migration skipped.^7")
        return
    end

    if #col == 0 then
        modules.ExecuteSql("ALTER TABLE `aty_fishing` ADD COLUMN `dailyStats` LONGTEXT DEFAULT NULL", {})

        local verify = modules.ExecuteSql("SHOW COLUMNS FROM `aty_fishing` LIKE 'dailyStats'", {})
        if verify and #verify > 0 then
            print("^2[aty_fishing] Added missing dailyStats column to aty_fishing table.^7")
        else
            print("^1[aty_fishing] Failed to add the dailyStats column — daily limits will not persist across restarts.^7")
        end
    end
end)

local SAVE_QUERY = 'UPDATE aty_fishing SET experience = ?, playerLevel = ?, tasks = ?, dailyStats = ? WHERE identifier = ?'

local function saveArgs(identifier, data)
    return {
        data.experience,
        data.playerLevel,
        json.encode(data.tasks),
        json.encode(data.dailyStats or {}),
        identifier
    }
end

local function SavePlayerDataByIdentifier(identifier)
    local data = identifier and PlayerDataCache[identifier]
    if not data then return end

    modules.ExecuteSql(SAVE_QUERY, saveArgs(identifier, data))
end

local function SavePlayerData(src)
    SavePlayerDataByIdentifier(modules.GetIdentifier(src))
end

-- Fire-and-forget variant for shutdown paths. ExecuteSql yields on a promise,
-- which is not safe once the resource is tearing down; ExecuteSqlAsync is
-- explicitly built to be callable outside a coroutine.
local function FlushPlayerDataByIdentifier(identifier)
    local data = identifier and PlayerDataCache[identifier]
    if not data then return false end

    modules.ExecuteSqlAsync(SAVE_QUERY, saveArgs(identifier, data))
    return true
end

-- Everything earned since the last autosave used to be lost whenever the server
-- or the resource stopped: progress only reached the database on playerDropped
-- and on a 5 minute timer, and neither runs on shutdown.
local function FlushAllPlayerData(reason)
    local saved = 0
    for identifier in pairs(PlayerDataCache) do
        if FlushPlayerDataByIdentifier(identifier) then saved = saved + 1 end
    end

    if saved > 0 then
        print(("^2[aty_fishing] Flushed %d player record(s) on %s.^7"):format(saved, reason))
    end
end

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    FlushAllPlayerData("resource stop")
end)

-- txAdmin gives a few seconds of warning before a scheduled restart, which is
-- far more headroom than onResourceStop.
AddEventHandler('txAdmin:events:serverShuttingDown', function()
    FlushAllPlayerData("server shutdown")
end)

-- Returns the player's daily counters, resetting them when the date changes
local function GetDailyStats(playerCache)
    local today = os.date("%Y-%m-%d")
    if type(playerCache.dailyStats) ~= "table" or playerCache.dailyStats.date ~= today then
        playerCache.dailyStats = { date = today, caught = 0, sold = 0 }
    end
    return playerCache.dailyStats
end

-- Zone editing is admin-only. Checked on every mutation, not just on the command,
-- because the NUI callbacks are reachable by any client.
function HasZonePermission(source)
    if source == 0 then return true end

    local perms = (Config.ZoneCreatorMenu and Config.ZoneCreatorMenu.permissions) or {}
    if #perms == 0 then return false end

    for _, group in ipairs(perms) do
        if IsPlayerAceAllowed(source, group) or IsPlayerAceAllowed(source, 'aty_fishing.' .. group) then
            return true
        end
    end

    if Utils.Framework == 'qb-core' then
        local hasPermission = Utils.FrameworkObject.Functions and Utils.FrameworkObject.Functions.HasPermission
        if hasPermission then
            for _, group in ipairs(perms) do
                if hasPermission(source, group) then return true end
            end
        end
    elseif Utils.Framework == 'es_extended' then
        local xPlayer = modules.GetPlayer(source)
        if xPlayer and xPlayer.getGroup then
            local playerGroup = xPlayer.getGroup()
            for _, group in ipairs(perms) do
                if playerGroup == group then return true end
            end
        end
    end

    return false
end

local zoneAccessHintShown = false

local function DenyZoneAccess(source, action)
    print(("^1[aty_fishing] Unauthorized zone %s attempt by %s (id: %s)^7"):format(action, GetPlayerName(source) or "unknown", source))
    shared.Notify(_L("no_permission"), 'error', source)

    -- Once per run: an admin who is refused has no way to tell which door was checked.
    -- Being in group.admin is not enough on its own, because the check looks for the
    -- exact names below, not for "has command access".
    if zoneAccessHintShown then return end
    zoneAccessHintShown = true

    local perms = (Config.ZoneCreatorMenu and Config.ZoneCreatorMenu.permissions) or {}
    local names = {}
    for _, group in ipairs(perms) do
        names[#names + 1] = group
        names[#names + 1] = 'aty_fishing.' .. group
    end

    print(("^3[aty_fishing] The zone creator opens for a player who holds any of these ACE objects: %s. "
        .. "To let your admins in, add for example `add_ace group.admin aty_fishing.admin allow` to server.cfg, "
        .. "or on qb-core give the player the permission with `/addpermission <id> admin`. "
        .. "On es_extended the player's group must equal one of Config.ZoneCreatorMenu.permissions.^7")
        :format(#names > 0 and table.concat(names, ", ") or "(none, Config.ZoneCreatorMenu.permissions is empty)"))
end

-- Whether an item counts towards the daily limits (respects DailyLimits.FishOnly)
local function IsLimitedItem(itemId)
    local dl = Config.DailyLimits
    if not dl or not dl.FishOnly then return true end
    return type(itemId) == "string" and itemId:sub(1, 5) == "fish_"
end

function LoadPlayerData(src)
    local identifier = modules.GetIdentifier(src)
    if not identifier then return nil end

    IdentifierToSource[identifier] = src

    if PlayerDataCache[identifier] then
        return PlayerDataCache[identifier]
    end

    local result = modules.ExecuteSql('SELECT * FROM aty_fishing WHERE identifier = ?', { identifier })

    if result and #result > 0 then
        local data = result[1]
        data.tasks = json.decode(data.tasks) or {}
        data.playerLevel = tonumber(data.playerLevel) or 1
        data.experience = tonumber(data.experience) or 0
        data.dailyStats = (type(data.dailyStats) == "string" and json.decode(data.dailyStats)) or nil
        data.inventory = {}
        data.nextLevelExp = (Levels[data.playerLevel + 1] and Levels[data.playerLevel + 1].exp) or 0

        PlayerDataCache[identifier] = data
        return data
    end

    local playerName = modules.GetPlayerNameBySource(src)
    modules.ExecuteSql('INSERT INTO aty_fishing (identifier, name, experience, playerLevel, tasks) VALUES (?, ?, ?, ?, ?)', { identifier, playerName, 0, 1, json.encode({}) })

    local newData = {
        name = playerName,
        experience = 0,
        playerLevel = 1,
        nextLevelExp = (Levels[2] and Levels[2].exp) or 0,
        tasks = {},
        inventory = {}
    }
    PlayerDataCache[identifier] = newData
    return newData
end

function filterInventoryItems(inventory)
    local items = {}
    
    for _, item in pairs(inventory) do
        if Items[item.name] then
            table.insert(items, {
                name = item.name,
                count = ((item.count and item.count) or item.amount) or 0,
                label = Items[item.name].label,
                image = Items[item.name].image,
            })
        end
    end

    return items
end

modules.RegisterCallback("aty_fishing:purchaseItems", function(source, data)
    local player = modules.GetPlayer(source)
    if not player then return false end

    if type(data) ~= "table" or type(data.items) ~= "table" or #data.items == 0 then return false end

    local paymentMethod = (data.paymentMethod == "bank") and "bank" or "cash"
    local playerCache = LoadPlayerData(source)
    local playerLevel = (playerCache and playerCache.playerLevel) or 1
    local maxCount = tonumber(Config.MaxPurchaseCount) or 100

    -- The basket is re-priced from Items; data.totalPrice is deliberately ignored
    local totalPrice = 0
    local basket = {}

    for _, entry in ipairs(data.items) do
        local itemInfo = Items[entry and entry.id]
        local count = math.floor(tonumber(entry and entry.count) or 0)

        if not itemInfo or not itemInfo.buyPrice or itemInfo.buyPrice <= 0 then
            print(("^1[aty_fishing] Purchase rejected: '%s' is not purchasable (player %s)^7"):format(tostring(entry and entry.id), GetPlayerName(source)))
            return false
        end

        if count < 1 or count > maxCount then
            print(("^1[aty_fishing] Purchase rejected: invalid count %s for '%s' (player %s)^7"):format(tostring(entry and entry.count), itemInfo.id, GetPlayerName(source)))
            return false
        end

        if (itemInfo.level or 1) > playerLevel then
            shared.Notify(_L("level_too_low", itemInfo.level), 'error', source)
            return false
        end

        totalPrice = totalPrice + (itemInfo.buyPrice * count)
        basket[#basket + 1] = { id = itemInfo.id, count = count }
    end

    if totalPrice <= 0 then return false end

    if not modules.HasMoney(source, totalPrice, paymentMethod) then
        shared.Notify(_L("not_enough_money"), 'error', source)
        return false
    end

    modules.RemoveMoney(source, totalPrice, paymentMethod)

    local licenseItem = (Config.FishingLicense and Config.FishingLicense.Item) or "fishing_license"

    for _, item in ipairs(basket) do
        local metadata = item.id == Config.RodItem and { level = 1, health = 100, hasBody = false, hasHook = false, hasLine = false } or {}
        modules.AddItem(source, item.id, item.count, metadata)

        -- Buying the card also issues the permit and registers it with the MDT
        if item.id == licenseItem then
            GrantFishingLicense(source)
            shared.Notify(_L("license_granted"), 'success', source)
        end
    end

    shared.Notify(_L("purchase_success", totalPrice) , 'success', source)
    return filterInventoryItems(modules.GetInventory(source))
end)

modules.RegisterCallback("aty_fishing:sellItem", function(source, data)
    local amount = tonumber(data.amount) or 0
    if amount <= 0 or not Items[data.name] then return false end

    if not modules.HasItem(source, data.name, amount) then
        shared.Notify(_L("dont_have_item"), 'error', source)
        return false
    end

    -- A suspended licence is a trading ban, not a fishing ban
    local allowed, saleReason = CheckFishingSalePermission(source)
    if not allowed then
        shared.Notify(_L(saleReason or "license_suspended_sell"), 'error', source)
        return false
    end

    local dl = Config.DailyLimits
    if dl and dl.Enabled and (dl.SellLimit or 0) > 0 and IsLimitedItem(data.name) then
        local playerCache = LoadPlayerData(source)
        if playerCache then
            local stats = GetDailyStats(playerCache)
            if stats.sold + amount > dl.SellLimit then
                shared.Notify(_L("daily_sell_limit", dl.SellLimit, math.max(0, dl.SellLimit - stats.sold)), 'error', source)
                return false
            end
            stats.sold = stats.sold + amount
        end
    end

    local price = Items[data.name].sellPrice
    modules.RemoveItem(source, data.name, amount)
    modules.AddMoney(source, price * amount)

    local newInv = modules.GetInventory(source)
    return filterInventoryItems(newInv)
end)

modules.RegisterCallback("aty_fishing:getPlayerData", function(src, shouldGetInv)
    local data = LoadPlayerData(src)
    if not data then return false end

    if shouldGetInv then
        data.inventory = filterInventoryItems(modules.GetInventory(src))
    end

    -- Only what the UI actually reads. The cache row also holds the player's
    -- identifier (license/citizenid), which has no business being in the NUI.
    return {
        playerData = {
            playerLevel = data.playerLevel,
            experience = data.experience,
            nextLevelExp = (Levels[(data.playerLevel or 1) + 1] and Levels[(data.playerLevel or 1) + 1].exp) or 0,
            tasks = data.tasks or {},
            inventory = data.inventory or {},
        }
    }
end)

modules.RegisterCallback("aty_fishing:saveZone", function(source, data)
    if not HasZonePermission(source) then
        DenyZoneAccess(source, "save")
        return { success = false, error = "No permission." }
    end

    if type(data) ~= "table" or not data.id or data.id == "" then
        return { success = false, error = "Missing zone data.", errorKey = "zone_err_no_name" }
    end

    if type(data.name) ~= "string" or data.name:gsub("%s", "") == "" then
        return { success = false, error = "Missing zone name.", errorKey = "zone_err_no_name" }
    end

    -- The area has to be real numbers: a bad point would break the zone for every player
    local points = data.coordinates
    local minPoints = data.zoneType == "circle" and 1 or 3
    local pointsOk = type(points) == "table" and #points >= minPoints
    if pointsOk then
        for _, p in ipairs(points) do
            if type(p) ~= "table" or type(p.x) ~= "number" or type(p.y) ~= "number" or type(p.z) ~= "number" then
                pointsOk = false
                break
            end
        end
    end
    if not pointsOk then
        return { success = false, error = "Missing area.", errorKey = "zone_err_no_points" }
    end

    -- Diving zones pay out of Config.Diving.Items; every other zone needs its own fish
    if not data.isDiving and (type(data.items) ~= "table" or #data.items == 0) then
        return { success = false, error = "No fish listed.", errorKey = "zone_err_no_items" }
    end

    if data.zoneType == "circle" then
        data.radius = math.min(math.max(tonumber(data.radius) or 50.0, 5.0), 500.0)
    end

    local zones = ReadZonesFile()

    local found = false
    for i, z in ipairs(zones) do
        if z.id == data.id then
            zones[i] = data
            found = true
            break
        end
    end

    if not found then
        table.insert(zones, data)
    end

    PublishZones(zones)
    return { success = true }
end)

modules.RegisterCallback("aty_fishing:deleteZone", function(source, data)
    if not HasZonePermission(source) then
        DenyZoneAccess(source, "delete")
        return { success = false, error = "No permission." }
    end

    if not data or not data.id then
        return { success = false, error = "Eksik zone verisi." }
    end

    local zones = ReadZonesFile()

    local found = false
    for i, z in ipairs(zones) do
        if z.id == data.id then
            table.remove(zones, i)
            found = true
            break
        end
    end

    if found then
        PublishZones(zones)
        return { success = true }
    else
        return { success = false, error = "Zone bulunamadı." }
    end
end)

-- Accepted bait items, best first
local BaitItems = { "legendary_lure", "lure", "shrimp", "worm" }

local function CheckBait(source)
    for _, id in ipairs(BaitItems) do
        if modules.HasItem(source, id, 1) then return id end
    end
    return false
end

modules.RegisterCallback("aty_fishing:checkBait", function(source)
    return CheckBait(source)
end)

-- Bounding-box proximity test. Replaces the old 300m check against a single
-- polygon vertex, which was loose enough to be meaningless.
local function IsNearZone(coords, zoneData)
    if not zoneData.coordinates or #zoneData.coordinates == 0 then return false end
    local buffer = tonumber(Config.ZoneDistanceTolerance) or 75.0

    if zoneData.zoneType == 'circle' then
        -- Horizontal only. Measuring in 3D counted depth as distance, so a diver deep below
        -- the centre of a circle zone was treated as being outside it.
        local c = zoneData.coordinates[1]
        local dx, dy = coords.x - c.x, coords.y - c.y
        local r = (tonumber(zoneData.radius) or 50.0) + buffer
        return dx * dx + dy * dy <= r * r
    end

    local minX, maxX, minY, maxY = math.huge, -math.huge, math.huge, -math.huge
    for _, p in ipairs(zoneData.coordinates) do
        if p.x < minX then minX = p.x end
        if p.x > maxX then maxX = p.x end
        if p.y < minY then minY = p.y end
        if p.y > maxY then maxY = p.y end
    end

    return coords.x >= minX - buffer and coords.x <= maxX + buffer
       and coords.y >= minY - buffer and coords.y <= maxY + buffer
end

-- server/diving.lua checks diving loot against the same zone shape
ZoneContains = IsNearZone

-- Config.FishAnywhere: the client asks for this id when it is outside every zone
local OPEN_WATER_ID = "__open_water"

local function FishAnywhereEnabled()
    return Config.FishAnywhere and Config.FishAnywhere.Enabled == true
end

local function GetOpenWaterZone()
    local cfg = Config.FishAnywhere or {}
    return {
        id = OPEN_WATER_ID,
        name = "Open water",
        items = cfg.Items or {},
        isPublicZone = cfg.RequireLicense ~= false,
        openWater = true,
    }
end

-- 2D point-in-zone (z is ignored: a pier sits above the water it covers)
local function IsInsideZone(coords, zone)
    local pts = zone.coordinates
    if type(pts) ~= "table" or #pts == 0 then return false end

    if zone.zoneType == "circle" then
        local dx, dy = coords.x - pts[1].x, coords.y - pts[1].y
        local r = tonumber(zone.radius) or 50.0
        return dx * dx + dy * dy <= r * r
    end

    if #pts < 3 then return false end
    local inside, j = false, #pts
    for i = 1, #pts do
        local a, b = pts[i], pts[j]
        if ((a.y > coords.y) ~= (b.y > coords.y))
            and (coords.x < (b.x - a.x) * (coords.y - a.y) / (b.y - a.y) + a.x) then
            inside = not inside
        end
        j = i
    end
    return inside
end

local function FindZoneAt(coords)
    for _, z in ipairs(Zones) do
        if not z.isDiving and IsInsideZone(coords, z) then return z end
    end
end

local function GetZoneById(zoneId)
    if not zoneId then return nil end
    for _, z in ipairs(Zones) do
        if z.id == zoneId then return z end
    end
    return nil
end

-- The zone a fishing request is about. "Open water" is only honoured when Config.FishAnywhere
-- is on, and never for a player who is actually standing in a zone: that zone's rules (licence,
-- illegal-fishing alerts, tournaments) apply, so asking for open water cannot be used to dodge them.
local function ResolveFishingZone(source, zoneId)
    if zoneId ~= OPEN_WATER_ID then return GetZoneById(zoneId) end
    if not FishAnywhereEnabled() then return nil end
    return FindZoneAt(GetEntityCoords(GetPlayerPed(source))) or GetOpenWaterZone()
end

-- Single source of truth for what gets caught. Applies the same level gate the
-- client uses so the minigame and the reward can't disagree.
local function RollZoneItem(zoneData, bait, playerLevel)
    if not zoneData.items then return nil end

    local baitInfo = Items[bait]
    local baitStats = (baitInfo and baitInfo.baitStats) or { luck = 1.0, rarityWeights = { common = 1.0 } }

    local pool, totalWeight = {}, 0

    for _, item in ipairs(zoneData.items) do
        local itemInfo = Items[item.id]
        if itemInfo and (itemInfo.level or 1) <= playerLevel then
            local rarity = itemInfo.rarity or 'common'
            local rarityWeight = (baitStats.rarityWeights and baitStats.rarityWeights[rarity]) or 1.0
            local weight = (item.chance or 50) * rarityWeight * (baitStats.luck or 1.0)

            if weight > 0 then
                pool[#pool + 1] = { id = item.id, weight = weight }
                totalWeight = totalWeight + weight
            end
        end
    end

    if totalWeight <= 0 then return nil end

    local rand = math.random() * totalWeight
    local current = 0
    for _, item in ipairs(pool) do
        current = current + item.weight
        if rand <= current then return item.id end
    end

    return pool[#pool].id
end

function UpdateProgress(source, chosenItem, zoneId)
    local identifier = modules.GetIdentifier(source)
    local playerCache = PlayerDataCache[identifier]
    if not playerCache then return end

    local expToAdd = 0
    local rewardMoney = 0
    local completedTask = false

    local lobby = GetPlayerLobby(identifier)
    if lobby and lobby.activeMission then
        local mission = lobby.activeMission
        if zoneId == mission.zoneId then
            if not mission.requiredFish or mission.requiredFish == chosenItem then
                lobby.missionProgress = lobby.missionProgress + 1
                for _, p in ipairs(lobby.players) do
                    if p.identifier == identifier then
                        p.missionProgress = (p.missionProgress or 0) + 1
                        break
                    end
                end
                SyncLobby(lobby)
                
                if lobby.missionProgress >= mission.target then
                    for _, p in ipairs(lobby.players) do
                        local pSrc = tonumber(p.id)
                        if GetPlayerName(pSrc) then
                            modules.AddMoney(pSrc, mission.reward)
                            shared.Notify(_L("multiplayer_completed", mission.reward), "success", pSrc)
                        end
                    end
                    lobby.activeMission = nil
                    lobby.missionProgress = 0
                    lobby.missionEndTime = 0
                    SyncLobby(lobby)
                end
            end
        end
    end
    
    -- Assign back so a freshly created table is actually persisted on the cache
    playerCache.tasks = playerCache.tasks or {}
    local playerTasks = playerCache.tasks

    if Tasks then
        for _, configTask in ipairs(Tasks) do
            local taskProg = nil
            for _, t in ipairs(playerTasks) do
                if t.id == configTask.id then taskProg = t break end
            end
            
            if not taskProg then
                taskProg = { id = configTask.id, progress = 0 }
                table.insert(playerTasks, taskProg)
            end
            
            if taskProg.progress < configTask.goal then
                if not configTask.requiredFish or configTask.requiredFish == chosenItem then
                    taskProg.progress = taskProg.progress + 1
                    if taskProg.progress >= configTask.goal then
                        expToAdd = expToAdd + configTask.exp
                        playerCache.experience = playerCache.experience + configTask.exp
                        rewardMoney = rewardMoney + configTask.reward
                        completedTask = true
                        shared.Notify(_L("task_completed", configTask.label), "success", source)
                    end
                end
            end
        end
    end

    if rewardMoney > 0 then modules.AddMoney(source, rewardMoney) end

    -- Completing a task is rare and painful to lose, so it goes to the database
    -- immediately rather than waiting for the next autosave.
    if completedTask then SavePlayerDataByIdentifier(identifier) end

    return expToAdd
end

-- Licence logic lives in server/license.lua (permit + MDT record + carried card)

-- Illegal zones ping the police. Sent from the server so a modified client
-- can't just skip the alert.
local IllegalAlertCooldown = {}

local function SendIllegalFishingAlert(source, zoneData)
    local cfg = Config.IllegalFishing
    if not cfg or not cfg.DispatchAlert then return end
    if not zoneData.isIllegal then return end
    if GetResourceState('aty_dispatchv2') ~= 'started' then return end

    local now = GetGameTimer()
    local last = IllegalAlertCooldown[source]
    if last and (now - last) < ((cfg.AlertCooldown or 180) * 1000) then return end

    if math.random(100) > (cfg.AlertChance or 35) then return end
    IllegalAlertCooldown[source] = now

    local coords = GetEntityCoords(GetPlayerPed(source))
    local suspect = cfg.Anonymous and _L("dispatch_unknown_suspect")
        or (modules.GetPlayerNameBySource(source) or _L("dispatch_unknown_suspect"))

    TriggerEvent("aty_dispatchv2:server:sendDispatch", {
        blipType = cfg.BlipSprite or 68,
        id = ("aty_fishing_illegal_%s_%s"):format(source, now),
        title = _L("dispatch_illegal_title"),
        blipName = _L("dispatch_illegal_title"),
        code = cfg.Code or "10-66",
        icon = "officer-bg.svg",
        urgent = false,
        units = {},
        information = {
            suspectName = suspect,
            location = zoneData.name or _L("dispatch_unknown_location"),
            coords = { x = coords.x, y = coords.y, z = coords.z },
        },
        colors = cfg.Colors or { "3B82F6", "1D4ED8" },
    }, cfg.Jobs or { "police" })

    -- Leave a paper trail so police can act on it after the fact
    FileIllegalFishingReport(source, zoneData)
end

local FishingCooldown = {}
local FISHING_COOLDOWN_MS = 2500

-- One entry per cast, created by aty_fishing:beginCast (which checks the rod and bait) and
-- consumed by startCatch. The bite timer used to run only on the client, so nothing stopped a
-- client from asking for a catch the instant it liked - with no rod, no wait and no cast.
local CastSessions = {}
local BITE_TOLERANCE_MS = 400

local RARITY_TIER = { common = 1, uncommon = 2, rare = 3, epic = 4, legendary = 5 }

--- Same bite-wait rules the client used to apply, now decided here
local function BiteWaitFor(rodMeta, bait)
    local rodLevel = tonumber(rodMeta and rodMeta.level) or 1
    local minWait = math.max(5000, 15000 - rodLevel * 500)
    local maxWait = math.max(10000, 25000 - rodLevel * 500)
    local wait = math.random(minWait, maxWait)

    local stats = Items[bait] and Items[bait].baitStats
    if stats and stats.waitTimeBonus then
        wait = math.floor(wait * (1 - stats.waitTimeBonus / 100))
    end

    return wait
end

--- Fight parameters for one catch. The interface plays them; the server keeps the
--- fastest possible finish so a result that arrives sooner is known to be fake.
local function BuildMinigame(itemId, rodLevel)
    local cfg = Config.Minigame or {}
    local tier = RARITY_TIER[(Items[itemId] or {}).rarity or 'common'] or 1

    local skill = math.max(0.3, 1.2 - (tonumber(rodLevel) or 1) * 0.05)
    local startDistance = math.random(30, 40)
    local pullPerSec = 7.5 / skill

    local prompts = 0
    if cfg.KeyPrompts ~= false then
        prompts = math.min(4, math.floor((tier + 1) / 2) + math.random(0, 1))
    end

    local keys = {}
    for _, k in ipairs(cfg.PromptKeys or { "E", "Q", "R", "F" }) do
        if type(k) == "string" and #k == 1 then keys[#keys + 1] = k:upper() end
    end
    if #keys == 0 then keys = { "E", "Q", "R", "F" } end

    return {
        startDistance = startDistance,
        pullPerSec = pullPerSec,
        skill = skill,
        tier = tier,
        prompts = prompts,
        promptWindow = math.floor((tonumber(cfg.PromptWindow) or 1.4) * 1000) - (tier - 1) * 80,
        promptKeys = keys,
        -- Perfect play from the first frame; 0.6 leaves room for frame timing
        minMs = math.floor((startDistance - 1) / pullPerSec * 1000 * 0.6),
    }
end

-- The catch is rolled server-side the moment a fish bites and parked here until
-- the minigame resolves, so the fish shown in the UI is always the fish awarded.
local PendingCatches = {}
local PENDING_CATCH_TTL_MS = 120000

-- Up-front check so the player is told immediately instead of after waiting
-- out a full 5-25s bite timer.
modules.RegisterCallback("aty_fishing:canStartFishing", function(source, data)
    if type(data) ~= "table" then return { ok = false } end

    local zoneData = ResolveFishingZone(source, data.zoneId)
    if not zoneData then return { ok = false, reason = "cant_fish_here" } end

    local licensed, licenseReason = CheckFishingLicense(source, zoneData)
    if not licensed then
        return { ok = false, reason = licenseReason }
    end

    local playerCache = LoadPlayerData(source)
    local dl = Config.DailyLimits
    if playerCache and dl and dl.Enabled and (dl.CatchLimit or 0) > 0 then
        local stats = GetDailyStats(playerCache)
        if stats.caught >= dl.CatchLimit then
            return { ok = false, reason = "daily_catch_limit", arg = dl.CatchLimit }
        end
    end

    return { ok = true }
end)

-- One console hint per zone per minute, so a zone with no usable fish does not flood the log
local noFishHintAt = {}

-- Every refusal answers { error = <locale key>, arg = ... } and the client shows it. A bare
-- `false` used to end the session with no message at all, which is how a player standing in
-- the right place, with every item, came away with no idea what was wrong.
modules.RegisterCallback("aty_fishing:startCatch", function(source, data)
    if type(data) ~= "table" then return false end

    local playerCache = LoadPlayerData(source)
    if not playerCache then return { error = "server_no_response" } end

    if FishingCooldown[source] and (GetGameTimer() - FishingCooldown[source]) < FISHING_COOLDOWN_MS then
        return { error = "fishing_slow_down" }
    end

    -- A bite belongs to exactly one cast, and only after that cast's timer has run out
    local cast = CastSessions[source]
    CastSessions[source] = nil
    if not cast then return { error = "cast_first" } end
    if GetGameTimer() < cast.biteAt - BITE_TOLERANCE_MS then
        print(("^1[aty_fishing] Anti-Cheat: %s asked for a bite %dms before the cast allowed one^7")
            :format(GetPlayerName(source), cast.biteAt - GetGameTimer()))
        return { error = "fishing_slow_down" }
    end

    local bait = CheckBait(source)
    if not bait then return { error = "need_bait" } end

    local zoneData = ResolveFishingZone(source, data.zoneId)
    if not zoneData then return { error = "cant_fish_here" } end

    local castAt = GetEntityCoords(GetPlayerPed(source))
    if not zoneData.openWater and not IsNearZone(castAt, zoneData) then
        print(("^1[aty_fishing] Anti-Cheat: %s started a catch far from zone %s^7"):format(GetPlayerName(source), zoneData.id))
        return { error = "zone_too_far" }
    end

    local licensed, licenseReason = CheckFishingLicense(source, zoneData)
    if not licensed then
        return { error = licenseReason or "need_fishing_license" }
    end

    local dl = Config.DailyLimits
    if dl and dl.Enabled and (dl.CatchLimit or 0) > 0 then
        local stats = GetDailyStats(playerCache)
        if stats.caught >= dl.CatchLimit then
            return { error = "daily_catch_limit", arg = dl.CatchLimit }
        end
    end

    -- Hand back the existing roll rather than a new one, otherwise this callback
    -- could be spammed until a rare fish comes up.
    --
    -- A roll survives a minigame that was closed without a result (stopping the session does
    -- not tell the server), so it is only handed back for the same zone, and the cast position is
    -- refreshed. Otherwise a player who moved and cast again was checked against where the old
    -- roll was made and had the catch refused as "far from zone".
    local pending = PendingCatches[source]
    if pending and pending.zoneId ~= zoneData.id then pending = nil end
    if pending and (GetGameTimer() - pending.time) < PENDING_CATCH_TTL_MS then
        pending.castAt = castAt
    else
        local chosenItem = RollZoneItem(zoneData, bait, playerCache.playerLevel or 1)
        if not chosenItem then
            local last = noFishHintAt[zoneData.id]
            if not last or (GetGameTimer() - last) > 60000 then
                noFishHintAt[zoneData.id] = GetGameTimer()
                if zoneData.openWater then
                    print(("^3[aty_fishing] %s could not catch anything in open water: Config.FishAnywhere.Items is empty, or every fish in it needs a level above %d.^7")
                        :format(GetPlayerName(source) or source, playerCache.playerLevel or 1))
                else
                    print(("^3[aty_fishing] %s could not catch anything in zone '%s' (%s): it lists no fish, or every fish listed needs a level above %d. Edit the zone in /%s.^7")
                        :format(GetPlayerName(source) or source, tostring(zoneData.name), tostring(zoneData.id), playerCache.playerLevel or 1,
                            (Config.ZoneCreatorMenu and Config.ZoneCreatorMenu.command) or 'zonecreator'))
                end
            end
            return { error = "zone_no_fish" }
        end

        pending = { item = chosenItem, bait = bait, zoneId = zoneData.id, time = GetGameTimer(),
            openWater = zoneData.openWater, castAt = castAt }
        PendingCatches[source] = pending
    end

    -- A fresh fight every time the minigame is shown, timed from now
    local fight = BuildMinigame(pending.item, cast.rodLevel)
    pending.shownAt = GetGameTimer()
    pending.minMs = fight.minMs
    fight.minMs = nil

    local itemInfo = Items[pending.item]
    return {
        bait = pending.bait,
        minigame = fight,
        item = {
            id = pending.item,
            label = itemInfo and itemInfo.label,
            image = itemInfo and itemInfo.image,
        }
    }
end)

-- The rod the player last used, by inventory slot. Everything that reads or writes rod
-- metadata goes through this instead of "the first fishing_rod in the inventory": ox_inventory
-- finds that with pairs(), so on a player carrying two rods it could return either one, and a
-- part was taken from the inventory and written into a rod the player was not holding.
ActiveRodSlot = {}

-- The rod at the slot the player used, or the first rod if that slot no longer holds one
local function GetActiveRod(source)
    local slot = ActiveRodSlot[source]
    if slot then
        local inventory = modules.GetInventory(source)
        if type(inventory) == "table" then
            for _, item in pairs(inventory) do
                if type(item) == "table" and item.slot == slot and item.name == Config.RodItem then
                    return item
                end
            end
        end
    end
    return modules.GetItem(source, Config.RodItem)
end

-- Starts the bite timer for one cast. Checks the rod and bait up front, picks the wait here
-- and tells the client how long it is.
modules.RegisterCallback("aty_fishing:beginCast", function(source)
    local rod = GetActiveRod(source)
    if not rod then return { error = "rod_not_found" } end

    local bait = CheckBait(source)
    if not bait then return { error = "need_bait" } end

    local meta = rod.metadata or rod.info or {}
    local wait = BiteWaitFor(meta, bait)

    CastSessions[source] = { biteAt = GetGameTimer() + wait, rodLevel = tonumber(meta.level) or 1 }
    return { wait = wait, bait = bait }
end)

local function ReadRodAtSlot(source, slot)
    local inventory = modules.GetInventory(source)
    if type(inventory) ~= "table" then return nil end
    for _, item in pairs(inventory) do
        if type(item) == "table" and item.slot == slot and item.name == Config.RodItem then
            return item.metadata or item.info or {}
        end
    end
end

local metadataHintShown = false

-- Writes the rod metadata and reads it back. Returns false (and why) when the inventory did not
-- keep it, so the caller can undo whatever it already took from the player. The write used to be
-- fire-and-forget: when it failed the part had already been removed and was simply gone.
local function WriteRodMetadata(source, rod, meta, checkKey)
    local ok, err = pcall(modules.SetItemMetadata, source, Config.RodItem, meta, rod.slot)

    local stored = ok and ReadRodAtSlot(source, rod.slot)
    if ok and stored and stored[checkKey] == meta[checkKey] then
        return true
    end

    local inventory = (Utils and Utils.InventoryName) or "unknown"
    print(("^1[aty_fishing] Could not save the rod for %s (inventory: %s, slot: %s): %s^7")
        :format(GetPlayerName(source) or source, inventory, tostring(rod.slot),
            ok and "the inventory did not keep the new metadata" or tostring(err)))

    if not metadataHintShown and inventory == "qb-inventory" and GetResourceState("ox_inventory") == "started" then
        metadataHintShown = true
        print("^3[aty_fishing] ox_inventory and qb-inventory are both running, and aty_lib is using qb-inventory. ox_inventory answers qb-inventory's RemoveItem but not SetItemData, so items can be taken but item metadata cannot be saved. Stop qb-inventory (remove `ensure qb-inventory`) so aty_lib uses ox_inventory.^7")
    end

    return false
end

modules.RegisterCallback("aty_fishing:fishingResult", function(source, data)
    if type(data) ~= "table" then return false end

    -- Consume the pending catch; without one there is nothing to resolve
    local pending = PendingCatches[source]
    PendingCatches[source] = nil

    if not pending then
        print(("^1[aty_fishing] Anti-Cheat: %s sent a fishingResult with no pending catch^7"):format(GetPlayerName(source)))
        return false
    end

    if (GetGameTimer() - pending.time) >= PENDING_CATCH_TTL_MS then return false end

    local identifier = modules.GetIdentifier(source)
    local playerCache = LoadPlayerData(source)
    if not playerCache then return false end

    FishingCooldown[source] = GetGameTimer()

    if data.success and pending.minMs then
        local took = GetGameTimer() - (pending.shownAt or 0)
        if took < pending.minMs then
            print(("^1[aty_fishing] Anti-Cheat: %s won the minigame in %dms, the fight cannot be won under %dms^7")
                :format(GetPlayerName(source), took, pending.minMs))
            return false
        end
    end

    local bait = pending.bait
    if not modules.HasItem(source, bait, 1) then
        print(("^1[aty_fishing] Anti-Cheat: %s no longer holds the bait '%s'^7"):format(GetPlayerName(source), tostring(bait)))
        return false
    end

    local zoneData = pending.openWater and GetOpenWaterZone() or GetZoneById(pending.zoneId)
    if not zoneData then return false end

    local here = GetEntityCoords(GetPlayerPed(source))
    local tooFar
    if pending.openWater then
        -- open water has no boundary, so hold the player to where they cast
        local maxDist = tonumber(Config.FishAnywhere and Config.FishAnywhere.MaxDistance) or 15.0
        tooFar = not pending.castAt or #(here - pending.castAt) > maxDist
    else
        tooFar = not IsNearZone(here, zoneData)
    end
    if tooFar then
        if pending.openWater then
            print(("^1[aty_fishing] Anti-Cheat: %s resolved an open-water catch more than %sm from where they cast^7")
                :format(GetPlayerName(source), tostring(Config.FishAnywhere and Config.FishAnywhere.MaxDistance or 15.0)))
        else
            print(("^1[aty_fishing] Anti-Cheat: %s resolved fishing far from zone %s^7"):format(GetPlayerName(source), zoneData.id))
        end
        return false
    end

    modules.RemoveItem(source, bait, 1)

    if data.success then
        -- Decided at bite time. data.item is never trusted.
        local chosenItem = pending.item

        local dl = Config.DailyLimits
        if dl and dl.Enabled and (dl.CatchLimit or 0) > 0 and IsLimitedItem(chosenItem) then
            local stats = GetDailyStats(playerCache)
            if stats.caught >= dl.CatchLimit then
                shared.Notify(_L("daily_catch_limit", dl.CatchLimit), "error", source)
                return false
            end
            stats.caught = stats.caught + 1
        end

        modules.AddItem(source, chosenItem, 1)

        local itemInfo = Items[chosenItem] or { label = "Fish", image = "fish.png", exp = 10 }
        local expToAdd = itemInfo.exp or 10
        playerCache.experience = playerCache.experience + expToAdd
        
        if ActiveTournaments[pending.zoneId] then
            local t = ActiveTournaments[pending.zoneId]
            if not t.participants[identifier] then
                t.participants[identifier] = {
                    identifier = identifier,
                    name = GetPlayerName(source) or "Unknown",
                    score = 0,
                    rank = 0
                }
            end
            t.participants[identifier].score = t.participants[identifier].score + 1

            local pList = {}
            for _, p in pairs(t.participants) do table.insert(pList, p) end
            table.sort(pList, function(a, b) return a.score > b.score end)
            for i, p in ipairs(pList) do p.rank = i end

            -- Was a full GetPlayers() scan with a coord lookup per player on every
            -- single catch. Throttled so a busy tournament can't flood the network.
            local nowMs = GetGameTimer()
            if not t.lastSync or (nowMs - t.lastSync) >= 2000 then
                t.lastSync = nowMs
                local srcCoords = GetEntityCoords(GetPlayerPed(source))

                for _, src in ipairs(GetPlayers()) do
                    local sSrc = tonumber(src)
                    if #(GetEntityCoords(GetPlayerPed(sSrc)) - srcCoords) < 200.0 then
                        TriggerClientEvent('aty_fishing:syncTournaments', sSrc, ActiveTournaments)
                    end
                end
            end
        end
        
        SendIllegalFishingAlert(source, zoneData)

        local bonusExp = UpdateProgress(source, chosenItem, pending.zoneId)
        expToAdd = expToAdd + bonusExp

        -- A single catch can cross more than one level (treasure chests give 1000 exp),
        -- so keep levelling until the exp no longer covers the next tier.
        local gainedLevel = false
        local nextLevelData = Levels[(playerCache.playerLevel or 1) + 1]
        while nextLevelData and playerCache.experience >= nextLevelData.exp do
            playerCache.playerLevel = (playerCache.playerLevel or 1) + 1
            gainedLevel = true
            shared.Notify(_L("level_up", playerCache.playerLevel), "success", source)

            if nextLevelData.rewards then
                for _, reward in ipairs(nextLevelData.rewards) do
                    if reward.type == "money" then
                        modules.AddMoney(source, reward.amount)
                        shared.Notify(_L("reward_money", reward.amount), "success", source)
                    elseif reward.type == "item" then
                        modules.AddItem(source, reward.id, reward.count or 1)
                        shared.Notify(_L("reward_item", (reward.count or 1), reward.id), "success", source)
                    end
                end
            end

            nextLevelData = Levels[playerCache.playerLevel + 1]
        end

        if gainedLevel then SavePlayerDataByIdentifier(identifier) end

        return {
            label = itemInfo.label,
            image = itemInfo.image,
            exp = expToAdd,
            updatedData = {
                playerLevel = playerCache.playerLevel,
                experience = playerCache.experience,
                nextLevelExp = (Levels[playerCache.playerLevel + 1] and Levels[playerCache.playerLevel + 1].exp) or 0,
                -- Read from the cache: the old code referenced a local that only
                -- existed inside UpdateProgress, so this was always nil.
                tasks = playerCache.tasks or {}
            }
        }
    else
        local currentHealth = data.rodMetadata and data.rodMetadata.health or 100
        currentHealth = math.max(0, currentHealth - math.random(5, 15))

        local rod = GetActiveRod(source)
        if rod then
            local newMeta = rod.metadata or rod.info or {}
            newMeta.health = currentHealth
            pcall(modules.SetItemMetadata, source, Config.RodItem, newMeta, rod.slot)
        end
        return false
    end
end)

modules.RegisterCallback("aty_fishing:getAssemblyData", function(source)
    local rod = GetActiveRod(source)
    if not rod then return { inventory = {} } end

    local partIds = { "rod_body", "fishing_hook", "fishing_line" }
    local inventory = {}

    for _, partId in ipairs(partIds) do
        local count = 0
        local found = modules.GetItemCount(source, partId)
        if found then
            count = count + (found or 0)
        end
        table.insert(inventory, { name = partId, count = count })
    end

    return { inventory = inventory, slot = rod.slot, metadata = rod.metadata or rod.info or {} }
end)

modules.RegisterCallback("aty_fishing:getRodLevelData", function(source)
    local inventory = modules.GetInventory(source)
    local rods = {}

    for _, item in pairs(inventory) do
        if item.name == Config.RodItem then
            local meta = item.metadata or item.info or {}
            local currentLevel = meta.level or 1
            local nextLevel = currentLevel + 1
            local requirements = Config.RodLevelRequirements[nextLevel]
            
            local reqItems = {}
            if requirements then
                for _, req in ipairs(requirements.items) do
                    local count = modules.GetItemCount(source, req.id)
                    table.insert(reqItems, { id = req.id, label = req.label, required = req.count, current = count })
                end
            end

            table.insert(rods, {
                slot = item.slot,
                currentLevel = currentLevel,
                nextLevel = nextLevel,
                requirements = requirements,
                inventory = reqItems,
                health = meta.health or 100
            })
        end
    end

    if #rods == 0 then return { error = _L("rod_not_found") } end

    local fail = Config.RodUpgradeFailure or {}
    return {
        rods = rods,
        money = modules.GetMoney(source),
        failure = { money = fail.LoseMoney ~= false, items = fail.LoseItems ~= false },
    }
end)

modules.RegisterCallback("aty_fishing:upgradeRod", function(source, data)
    local slot = data.slot
    if not slot then return { success = false, error = "Invalid slot." } end

    local inventory = modules.GetInventory(source)
    local rod = nil
    for _, item in pairs(inventory) do
        if item.slot == slot and item.name == Config.RodItem then
            rod = item
            break
        end
    end

    if not rod then return { success = false, error = _L("rod_not_found") } end
    local metadataInfo = rod.metadata or rod.info or {}

    local currentLevel = metadataInfo.level or 1
    local nextLevel = currentLevel + 1
    local requirements = Config.RodLevelRequirements[nextLevel]

    if not requirements then
        return { success = false, error = _L("max_level_reached") }
    end

    if modules.GetMoney(source) < requirements.money then
        return { success = false, error = _L("not_enough_money") }
    end

    for _, item in ipairs(requirements.items) do
        if modules.GetItemCount(source, item.id) < item.count then
            return { success = false, error = _L("not_enough_items", item.id) }
        end
    end

    -- Rolled on the server: the client only ever learns the result
    local chance = math.min(math.max(tonumber(requirements.chance) or 100, 0), 100)
    local succeeded = math.random(1, 100) <= chance

    local fail = Config.RodUpgradeFailure or {}
    local takeMoney = succeeded or fail.LoseMoney ~= false
    local takeItems = succeeded or fail.LoseItems ~= false

    if takeMoney then
        modules.RemoveMoney(source, requirements.money)
    end
    if takeItems then
        for _, item in ipairs(requirements.items) do
            modules.RemoveItem(source, item.id, item.count)
        end
    end

    if not succeeded then
        shared.Notify(_L("rod_upgrade_failed", chance), 'error', source)
        return { success = false, failed = true, chance = chance, error = _L("rod_upgrade_failed", chance) }
    end

    local meta = rod.metadata or rod.info or {}
    meta.level = nextLevel
    modules.SetItemMetadata(source, Config.RodItem, meta, rod.slot)

    shared.Notify(_L("rod_leveled_up", nextLevel), 'success', source)
    return { success = true, level = nextLevel }
end)

-- Fixed part -> metadata key mapping. The client used to supply both halves,
-- which let any cheap item be swapped in for any rod part.
local RodParts = {
    rod_body     = "hasBody",
    fishing_hook = "hasHook",
    fishing_line = "hasLine",
}

local RodPartOrder = { "rod_body", "fishing_hook", "fishing_line" }

local function GetRodPartInventory(source)
    local inventory = {}
    for _, pid in ipairs(RodPartOrder) do
        table.insert(inventory, { name = pid, count = modules.GetItemCount(source, pid) or 0 })
    end
    return inventory
end

modules.RegisterCallback("aty_fishing:toggleRodPart", function(source, data)
    if type(data) ~= "table" then return {} end

    local partId = data.partId
    local metaKey = RodParts[partId]
    local action = data.action

    if not metaKey then
        print(("^1[aty_fishing] Anti-Cheat: %s sent invalid rod part '%s'^7"):format(GetPlayerName(source), tostring(partId)))
        return {}
    end

    if action ~= 'attach' and action ~= 'detach' then return {} end

    local rod = GetActiveRod(source)
    if not rod then
        shared.Notify(_L("rod_not_found"), 'error', source)
        return {}
    end

    local meta = rod.metadata or rod.info or {}

    if action == 'attach' then
        if meta[metaKey] then return { metadata = meta, inventory = GetRodPartInventory(source) } end
        if modules.GetItemCount(source, partId) < 1 then
            shared.Notify(_L("dont_have_item"), 'error', source)
            return {}
        end
        modules.RemoveItem(source, partId, 1)
        meta[metaKey] = true

        if not WriteRodMetadata(source, rod, meta, metaKey) then
            -- the rod did not keep the part: give it back instead of losing it
            modules.AddItem(source, partId, 1)
            meta[metaKey] = false
            shared.Notify(_L("rod_save_failed"), 'error', source)
            return { metadata = meta, inventory = GetRodPartInventory(source), error = "rod_save_failed" }
        end
    else
        if not meta[metaKey] then return { metadata = meta, inventory = GetRodPartInventory(source) } end
        modules.AddItem(source, partId, 1)
        meta[metaKey] = false

        if not WriteRodMetadata(source, rod, meta, metaKey) then
            -- the rod still has the part, so take back the copy that was just handed out
            modules.RemoveItem(source, partId, 1)
            meta[metaKey] = true
            shared.Notify(_L("rod_save_failed"), 'error', source)
            return { metadata = meta, inventory = GetRodPartInventory(source), error = "rod_save_failed" }
        end
    end

    return { metadata = meta, inventory = GetRodPartInventory(source) }
end)

Wait(1000)

modules.RegisterItem(Config.RodItem, function(source, item)
    local dl = Config.DailyLimits
    if dl and dl.Enabled and (dl.CatchLimit or 0) > 0 then
        local playerCache = LoadPlayerData(source)
        if playerCache then
            local stats = GetDailyStats(playerCache)
            if stats.caught >= dl.CatchLimit then
                shared.Notify(_L("daily_catch_limit", dl.CatchLimit), "error", source)
                return {}
            end
        end
    end

    local hasBait = CheckBait(source)

    if not hasBait then
        shared.Notify(_L("need_bait"), "error", source)
        return {}
    end

    -- The old code tested `metadataInfo` one line before declaring it, so the
    -- global lookup was always nil and this branch always ran.
    if type(item) ~= "table" then
        print("^3[aty_fishing] " .. _L("item_data_missing") .. "^7")
        item = modules.GetItem(source, Config.RodItem)
    end

    -- Remember the rod that was actually used; parts and wear are written to this one
    ActiveRodSlot[source] = item and tonumber(item.slot) or nil

    local metadataInfo = item and (item.metadata or item.info)
    if metadataInfo and next(metadataInfo) then
        TriggerClientEvent("aty_fishing:startFishing", source, metadataInfo)
    else
        print("^1[aty_fishing] " .. _L("rod_used_no_metadata") .. "^7")
        local defaultMeta = { level = 1, health = 100, hasBody = false, hasHook = false, hasLine = false }
        TriggerClientEvent("aty_fishing:startFishing", source, defaultMeta)
    end
end)

modules.RegisterItem("diving_suit", function(source)
    TriggerClientEvent("aty_fishing:useDivingSuit", source)
end)

ActiveTournaments = {}

-- Maintained alongside PlayerDataCache so this is a lookup instead of a scan
-- over every player (which called GetIdentifier once per player, per call).
local function GetPlayerSourceByIdentifier(identifier)
    if not identifier then return nil end

    local cached = IdentifierToSource[identifier]
    if cached and GetPlayerName(cached) then return cached end

    for _, src in ipairs(GetPlayers()) do
        src = tonumber(src)
        if modules.GetIdentifier(src) == identifier then
            IdentifierToSource[identifier] = src
            return src
        end
    end

    IdentifierToSource[identifier] = nil
    return nil
end

modules.RegisterCallback('aty_fishing:startTournament', function(source, data)
    if not Config.TournamentSystem then return { success = false } end
    if type(data) ~= "table" or not data.zoneId then
        return { success = false, error = "Missing data." }
    end

    -- The NUI sends these as strings from text inputs. Comparing a number to a
    -- string is a hard error in Lua, so coerce and range-check everything here.
    local reward = math.floor(tonumber(data.reward) or 0)
    local duration = math.floor(tonumber(data.duration) or 0)
    local minCatch = math.floor(tonumber(data.minCatch) or 0)

    local limits = Config.TournamentLimits or {}

    if reward <= 0 or reward > (limits.maxReward or 10000000) then
        shared.Notify(_L("invalid_reward"), "error", source)
        return { success = false }
    end

    if duration < (limits.minDuration or 1) or duration > (limits.maxDuration or 180) then
        shared.Notify(_L("invalid_duration", limits.minDuration or 1, limits.maxDuration or 180), "error", source)
        return { success = false }
    end

    if minCatch < 1 or minCatch > (limits.maxMinCatch or 500) then
        shared.Notify(_L("invalid_min_catch"), "error", source)
        return { success = false }
    end

    if not GetZoneById(data.zoneId) then
        return { success = false, error = "Unknown zone." }
    end

    if ActiveTournaments[data.zoneId] then
        shared.Notify(_L("tournament_active_error"), "error", source)
        return { success = false }
    end

    if modules.GetMoney(source) < reward then
        shared.Notify(_L("not_enough_money"), "error", source)
        return { success = false }
    end

    modules.RemoveMoney(source, reward)

    local startTime = os.time()
    local endTime = startTime + (duration * 60)

    ActiveTournaments[data.zoneId] = {
        id = modules.GetIdentifier(source) .. "_" .. startTime,
        zoneId = data.zoneId,
        host = modules.GetIdentifier(source),
        reward = reward,
        duration = duration,
        minCatch = minCatch,
        startTime = startTime * 1000,
        endTime = endTime * 1000,
        participants = {}
    }

    TriggerClientEvent('aty_fishing:syncTournaments', -1, ActiveTournaments)

    if Config.GlobalTournamentNotification then
        TriggerClientEvent('aty_fishing:client:broadcast', -1, _L("tournament_announcement", reward), "info")
    end

    shared.Notify(_L("tournament_started"), "success", source)
    return { success = true }
end)

CreateThread(function()
    while true do
        Wait(5000)
        local currentTime = os.time() * 1000
        local updated = false
        for zoneId, tournament in pairs(ActiveTournaments) do
            if currentTime >= tournament.endTime then
                local winner = nil
                local highestScore = -1
                
                for identifier, pData in pairs(tournament.participants) do
                    if pData.score >= tournament.minCatch and pData.score > highestScore then
                        highestScore = pData.score
                        winner = pData
                    end
                end
                
                if winner then
                    local pSrc = GetPlayerSourceByIdentifier(winner.identifier)
                    if pSrc then
                        modules.AddMoney(pSrc, tournament.reward)
                        shared.Notify(_L("won_tournament", tournament.reward), "success", pSrc)
                    else
                        print("[aty_fishing] " .. _L("tournament_winner_offline") .. winner.identifier)
                    end
                    TriggerClientEvent('aty_fishing:notifyTournamentEnd', -1, winner.name, tournament.reward, zoneId)
                else
                    -- Nobody qualified: give the prize back instead of burning it
                    local hostSrc = tournament.host and GetPlayerSourceByIdentifier(tournament.host)
                    if hostSrc then
                        modules.AddMoney(hostSrc, tournament.reward)
                        shared.Notify(_L("tournament_refunded", tournament.reward), "info", hostSrc)
                    elseif tournament.host then
                        print(("[aty_fishing] Tournament host %s is offline, prize of $%s was not refunded."):format(tournament.host, tournament.reward))
                    end
                    TriggerClientEvent('aty_fishing:notifyTournamentEnd', -1, "Nobody", 0, zoneId)
                end
                
                ActiveTournaments[zoneId] = nil
                updated = true
            end
        end
        if updated then
            TriggerClientEvent('aty_fishing:syncTournaments', -1, ActiveTournaments)
        end
    end
end)

Lobbies = {}

function CreateDefaultLobby(source)
    local identifier = modules.GetIdentifier(source)
    local name = GetPlayerName(source) or "Unknown"
    
    Lobbies[identifier] = {
        host = identifier,
        maxPlayers = 4,
        activeMission = nil,
        missionProgress = 0,
        missionEndTime = 0,
        players = {
            { id = source, identifier = identifier, name = name, isHost = true, missionProgress = 0 }
        }
    }
    return Lobbies[identifier]
end

-- identifier -> host identifier, so this is a lookup rather than a scan across
-- every lobby and every member on each call.
local LobbyMembership = {}

function GetPlayerLobby(identifier)
    if not identifier then return nil end

    local hostId = LobbyMembership[identifier]
    local lobby = hostId and Lobbies[hostId]

    if lobby then
        for _, p in ipairs(lobby.players) do
            if p.identifier == identifier then return lobby end
        end
        LobbyMembership[identifier] = nil
    end

    for host, candidate in pairs(Lobbies) do
        for _, p in ipairs(candidate.players) do
            if p.identifier == identifier then
                LobbyMembership[identifier] = host
                return candidate
            end
        end
    end

    return nil
end

-- Drops lobbies nobody is connected to any more
function PruneLobbies()
    for hostId, lobby in pairs(Lobbies) do
        local online = false
        for _, p in ipairs(lobby.players) do
            if GetPlayerName(p.id) then
                online = true
                break
            end
        end

        if not online then
            for _, p in ipairs(lobby.players) do
                LobbyMembership[p.identifier] = nil
            end
            Lobbies[hostId] = nil
        end
    end
end

function SyncLobby(lobby)
    if not lobby then return end
    
    if lobby.activeMission and lobby.missionEndTime then
        lobby.remainingTime = math.max(0, lobby.missionEndTime - os.time())
    end

    for _, p in ipairs(lobby.players) do
        if GetPlayerName(p.id) then
            TriggerClientEvent('aty_fishing:syncLobby', tonumber(p.id), lobby)
        end
    end
end

modules.RegisterCallback('aty_fishing:getMultiplayerLobby', function(source)
    local identifier = modules.GetIdentifier(source)
    if not identifier then return nil end
    
    local lobby = GetPlayerLobby(identifier)
    
    if lobby then
        for _, p in ipairs(lobby.players) do
            if p.identifier == identifier then
                p.id = source
                p.name = GetPlayerName(source) or "Unknown"
                break
            end
        end
        SyncLobby(lobby)
    else
        lobby = CreateDefaultLobby(source)
    end
    
    print(("^2[aty_fishing] Player %s (ID: %s) fetched lobby. Total players: %s^7"):format(GetPlayerName(source), source, #lobby.players))
    return lobby
end)

modules.RegisterCallback('aty_fishing:invitePlayer', function(source, data)
    local targetId = tonumber(data.targetId)
    if not targetId or not GetPlayerName(targetId) then
        shared.Notify(_L("player_not_found"), "error", source)
        return { success = false }
    end

    if targetId == source then
        shared.Notify(_L("cant_invite_self"), "error", source)
        return { success = false }
    end
    
    local identifier = modules.GetIdentifier(source)
    local lobby = GetPlayerLobby(identifier)
    
    if not lobby or lobby.host ~= identifier then
        shared.Notify(_L("only_host_invite"), "error", source)
        return { success = false }
    end
    
    if #lobby.players >= lobby.maxPlayers then
        shared.Notify(_L("lobby_full"), "error", source)
        return { success = false }
    end

    TriggerClientEvent('aty_fishing:receiveInvite', targetId, {
        hostName = GetPlayerName(source),
        hostSource = source
    })
    
    shared.Notify(_L("invite_sent"), "success", source)
    return { success = true }
end)

modules.RegisterCallback('aty_fishing:acceptInvite', function(source, data)
    local hostSource = tonumber(data.hostSource)
    if not hostSource or not GetPlayerName(hostSource) then
        return { success = false }
    end
    
    local hostIdentifier = modules.GetIdentifier(hostSource)
    local targetLobby = Lobbies[hostIdentifier]
    
    if not targetLobby then
        return { success = false }
    end
    
    if #targetLobby.players >= targetLobby.maxPlayers then
        shared.Notify(_L("lobby_already_full"), "error", source)
        return { success = false }
    end
    
    local identifier = modules.GetIdentifier(source)
    local currentLobby = GetPlayerLobby(identifier)
    
    -- Remove from current lobby
    if currentLobby then
        for i, p in ipairs(currentLobby.players) do
            if p.identifier == identifier then
                table.remove(currentLobby.players, i)
                break
            end
        end
        SyncLobby(currentLobby)
    end
    
    -- Add to new lobby
    table.insert(targetLobby.players, {
        id = source,
        identifier = identifier,
        name = GetPlayerName(source),
        isHost = false,
        missionProgress = 0
    })
    
    SyncLobby(targetLobby)
    return { success = true }
end)

modules.RegisterCallback('aty_fishing:kickPlayer', function(source, data)
    local targetIdentifier = data.targetId
    local identifier = modules.GetIdentifier(source)
    local lobby = Lobbies[identifier]
    
    if not lobby then return { success = false } end
    
    for i, p in ipairs(lobby.players) do
        if p.identifier == targetIdentifier then
            local pSrc = p.id
            table.remove(lobby.players, i)
            SyncLobby(lobby)
            
            -- Re-create their solo lobby
            local newLobby = CreateDefaultLobby(pSrc)
            SyncLobby(newLobby)
            shared.Notify(_L("kicked_lobby"), "error", pSrc)
            return { success = true }
        end
    end
    
    return { success = false }
end)

modules.RegisterCallback('aty_fishing:leaveLobby', function(source)
    local identifier = modules.GetIdentifier(source)
    local lobby = GetPlayerLobby(identifier)
    
    if not lobby then return { success = false } end
    
    if lobby.host == identifier then
        for _, p in ipairs(lobby.players) do
            if p.identifier ~= identifier then
                local newLobby = CreateDefaultLobby(p.id)
                SyncLobby(newLobby)
                shared.Notify(_L("lobby_disbanded"), "error", p.id)
            end
        end
        Lobbies[identifier] = nil
        local myLobby = CreateDefaultLobby(source)
        SyncLobby(myLobby)
    else
        for i, p in ipairs(lobby.players) do
            if p.identifier == identifier then
                table.remove(lobby.players, i)
                break
            end
        end
        SyncLobby(lobby)
        local myLobby = CreateDefaultLobby(source)
        SyncLobby(myLobby)
    end
    
    return { success = true }
end)

modules.RegisterCallback('aty_fishing:startMultiplayerMission', function(source, data)
    local missionId = tonumber(data.missionId)
    local identifier = modules.GetIdentifier(source)
    local lobby = Lobbies[identifier]
    
    if not lobby then
        return { success = false, error = "You are not a lobby host!" }
    end
    
    if lobby.activeMission then
        return { success = false, error = "A mission is already active!" }
    end
    
    local missionDef = nil
    for _, m in ipairs(Missions) do
        if m.id == missionId then
            missionDef = m
            break
        end
    end
    
    if not missionDef then
        return { success = false, error = "Mission not found!" }
    end

    local file = LoadResourceFile(GetCurrentResourceName(), 'shared/zones.json')
    local zones = json.decode(file or "[]")
    local zoneExists = false
    for _, z in ipairs(zones) do
        if z.id == missionDef.zoneId then
            zoneExists = true
            break
        end
    end

    if not zoneExists then
        shared.Notify(_L("mission_zone_not_active"), "error", source)
        return { success = false, error = "Zone not found." }
    end
    
    lobby.activeMission = missionDef
    lobby.missionProgress = 0
    lobby.missionEndTime = os.time() + (missionDef.time * 60)

    for _, p in ipairs(lobby.players) do
        p.missionProgress = 0
    end
    
    SyncLobby(lobby)
    
    for _, p in ipairs(lobby.players) do
        shared.Notify(_L("mission_started", missionDef.title), "success", p.id)
    end
    
    return { success = true }
end)

CreateThread(function()
    while true do
        Wait(5000)
        local currentTime = os.time()

        for hostId, lobby in pairs(Lobbies) do
            if lobby.activeMission and currentTime >= lobby.missionEndTime then
                for _, p in ipairs(lobby.players) do
                    local pSrc = tonumber(p.id)
                    if GetPlayerName(pSrc) then
                        shared.Notify(_L("mission_failed"), "error", pSrc)
                    end
                end
                lobby.activeMission = nil
                lobby.missionProgress = 0
                lobby.missionEndTime = 0
                SyncLobby(lobby)
            end
        end
    end
end)

AddEventHandler('playerDropped', function()
    local source = source
    RentedBoats[source] = nil
    FishingCooldown[source] = nil
    PendingCatches[source] = nil
    CastSessions[source] = nil
    IllegalAlertCooldown[source] = nil
    ActiveRodSlot[source] = nil

    local identifier = modules.GetIdentifier(source)
    if not identifier then return end
    
    local lobby = GetPlayerLobby(identifier)
    if not lobby then 
        SavePlayerData(source)
        PlayerDataCache[identifier] = nil
        return 
    end
    
    if lobby.host == identifier then
        for _, p in ipairs(lobby.players) do
            if p.identifier ~= identifier then
                local newLobby = CreateDefaultLobby(p.id)
                SyncLobby(newLobby)
                shared.Notify(_L("lobby_disbanded"), "error", p.id)
            end
        end
        Lobbies[identifier] = nil
    else
        for i, p in ipairs(lobby.players) do
            if p.identifier == identifier then
                table.remove(lobby.players, i)
                break
            end
        end
        SyncLobby(lobby)
    end

    SavePlayerData(source)
    PlayerDataCache[identifier] = nil
    IdentifierToSource[identifier] = nil
end)

CreateThread(function()
    while true do
        Wait(5 * 60 * 1000)

        -- Keys are identifiers, not sources (the old loop named them `src` and
        -- resolved a source for every one of them just to save by identifier).
        for identifier, _ in pairs(PlayerDataCache) do
            Wait(5)
            SavePlayerDataByIdentifier(identifier)

            -- Release entries whose player is no longer connected
            if not GetPlayerSourceByIdentifier(identifier) then
                PlayerDataCache[identifier] = nil
                IdentifierToSource[identifier] = nil
            end
        end

        PruneLobbies()
    end
end)

-- Rentals are tracked in RentedBoats so prices and refunds never depend on the client
local function FindBoatConfig(model)
    if type(model) ~= "string" then return nil end
    local peds = Config.BoatPeds and Config.BoatPeds.peds
    if not peds then return nil end

    for _, pedData in pairs(peds) do
        if pedData.active and pedData.boats then
            for _, boat in ipairs(pedData.boats) do
                if boat.model == model then return boat end
            end
        end
    end

    return nil
end

modules.RegisterCallback('aty_fishing:rentBoat', function(source, data)
    if RentedBoats[source] then
        shared.Notify(_L("already_rented_boat"), "error", source)
        return false
    end

    local boat = FindBoatConfig(data and data.model)
    if not boat then
        print(("^1[aty_fishing] Rent rejected: unknown boat model '%s' from %s^7"):format(tostring(data and data.model), GetPlayerName(source)))
        return false
    end

    -- Price comes from the config, never from the client
    local price = math.max(0, math.floor(tonumber(boat.rentPrice) or 0))

    local method
    if modules.HasMoney(source, price, "cash") then
        method = "cash"
    elseif modules.HasMoney(source, price, "bank") then
        method = "bank"
    end

    if not method then
        shared.Notify(_L("not_enough_money"), "error", source)
        return false
    end

    modules.RemoveMoney(source, price, method)
    RentedBoats[source] = { model = boat.model, price = price, method = method }

    return { success = true, model = boat.model, price = price }
end)

modules.RegisterCallback('aty_fishing:returnBoat', function(source)
    local rental = RentedBoats[source]
    if not rental then
        shared.Notify(_L("no_rented_boat"), "error", source)
        return false
    end

    RentedBoats[source] = nil

    local rate = tonumber(Config.BoatRefundRate) or 0.5
    local refund = math.floor(rental.price * math.min(math.max(rate, 0.0), 1.0))

    if refund > 0 then
        modules.AddMoney(source, refund, rental.method or "cash")
    end

    return { success = true, refund = refund }
end)

CreateThread(function ()
    local cfg = Config.ZoneCreatorMenu
    if not cfg or not cfg.active then return end

    if Utils.Framework == 'qb-core' then
        -- Commands.Add takes the first permission level and then any number of extra
        -- ones, and only the extras get a `command.<name>` ACE created for them. Passing
        -- just permissions[1] ('god') registered the command for gods alone: god is
        -- exempt from ACE creation and already holds every command, so a plain admin was
        -- refused by qb-core itself before HasZonePermission was ever asked, even though
        -- the config lists 'admin' too. (Lua tables are 1-indexed; cfg.permissions[0] was
        -- always nil, which registered the command with no permission at all.)
        Utils.FrameworkObject.Commands.Add(cfg.command, cfg.suggestion, {}, false, function(source)
            if not HasZonePermission(source) then
                DenyZoneAccess(source, "creator")
                return
            end
            TriggerClientEvent('aty_fishing:client:OpenZoneCreatorMenu', source)
        end, table.unpack(cfg.permissions))
    elseif Utils.Framework == 'es_extended' then
        Utils.FrameworkObject.RegisterCommand({ cfg.command }, cfg.permissions, function(xPlayer, args, showError)
            if not HasZonePermission(xPlayer.source) then
                DenyZoneAccess(xPlayer.source, "creator")
                return
            end
            xPlayer.triggerEvent('aty_fishing:client:OpenZoneCreatorMenu')
        end, false)
    else
        RegisterCommand(cfg.command, function(source)
            if not HasZonePermission(source) then
                DenyZoneAccess(source, "creator")
                return
            end
            TriggerClientEvent('aty_fishing:client:OpenZoneCreatorMenu', source)
        end, false)
    end
end)
