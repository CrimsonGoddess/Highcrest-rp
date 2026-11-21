while not modules or not next(modules) do
    Wait(100)
end

-- Player object cache.
--
-- Fetching a framework player is the most expensive call this library makes. The object lives
-- in the framework's own Lua state, so every fetch serializes it across resources: every field
-- (the whole inventory included) plus a fresh function reference for every method - 50+ on ESX
-- Legacy. Handing it on to the calling script then pays for it a second time, because a
-- function reference passed through a resource is wrapped in a new one (scheduler.lua, __pack ->
-- Citizen.GetFunctionReference). Scripts call GetPlayer several times per action, and every
-- helper below (money, items, identifier, needs) used to fetch the player again on top of that.
--
-- An entry is dropped the moment the framework announces a change for that player (money,
-- inventory, job, group, metadata, load, logout, drop), when this library changes the player
-- itself, and after Config.PlayerCacheTTL as a backstop for anything announced nowhere.
-- Methods on a cached object stay live - they are references to the framework's own closures -
-- so only plain fields can lag, and only within that window. A player that is not loaded (nil)
-- is never cached.
local playerCache = {}

-- Between a logout and the next login the framework can still hold the old character for a
-- while (es_extended 1.16 waits for pending account writes before it removes the player). An
-- entry fetched in that window would go on serving the departed character after the framework
-- has dropped it, so nothing is cached for a player from logout until they load again.
local unloading = {}

-- What does not change while a character is played: its identifier, and on ESX its group
-- (es_extended announces every group change). Presence loops in several scripts read these
-- for every player every few seconds - further apart than the player cache lives - so each
-- read refetched the whole player: on ESX 59 function references, about 0.4 ms, dozens of
-- times a second on a full server. Kept until the character unloads or the player drops,
-- never filled while a character is unloading.
local sessionCache = {}

-- identifier -> server id, filled with the session cache; a hit is checked against it before use
local srcByIdentifier = {}

-- Also the fallback for a config.lua kept from before this setting existed
local DEFAULT_TTL = 2000

local function cacheTTL()
    return tonumber(Config and Config.PlayerCacheTTL) or DEFAULT_TTL
end

--- Drops the cached object for one player. Global so the write wrappers in modules.lua (loaded
--- before this file) can reach it at call time.
function ForgetCachedPlayer(source)
    local src = tonumber(source)
    if src then playerCache[src] = nil end
end

local function markUnloading(source, state)
    local src = tonumber(source)
    if not src then return end
    playerCache[src] = nil
    local s = sessionCache[src]
    if s and s.identifier and srcByIdentifier[s.identifier] == src then srcByIdentifier[s.identifier] = nil end
    sessionCache[src] = nil
    unloading[src] = state or nil
end

local function sessionValue(src, key)
    local s = src and not unloading[src] and sessionCache[src]
    return s and s[key]
end

local function rememberSession(src, key, value)
    if not src or value == nil or unloading[src] then return end
    sessionCache[src] = sessionCache[src] or {}
    sessionCache[src][key] = value
    if key == "identifier" then srcByIdentifier[value] = src end
end

local function fetchPlayer(source)
    if Utils.Framework == "es_extended" then
        return Utils.FrameworkObject.GetPlayerFromId(source)
    elseif Utils.Framework == "qb-core" then
        return Utils.FrameworkObject.Functions.GetPlayer(source)
    end
end

modules.GetPlayer = function(source)
    local src = tonumber(source)
    local ttl = cacheTTL()
    if not src or ttl <= 0 or unloading[src] then return fetchPlayer(source) end

    local now = GetGameTimer()
    local entry = playerCache[src]
    -- age < 0: the game timer wrapped since the entry was stored; treat it as expired, or the
    -- entry would never age out
    local age = entry and now - entry.at
    if entry and age >= 0 and age < ttl then
        local player = entry.player
        -- es_extended: the job is always the live one. FiveM hands esx:setJob to the resources
        -- in no fixed order, so a script's own esx:setJob handler can run before the one below
        -- that drops this entry and would read the job from before the change. getJob is a
        -- reference to the live xPlayer: one small call instead of the whole player.
        if Utils.Framework == "es_extended" and player.getJob ~= nil then
            local ok, job = pcall(player.getJob)
            if ok and type(job) == "table" then player.job = job end
        end
        return player
    end

    local player = fetchPlayer(src)
    playerCache[src] = player and { player = player, at = now } or nil
    return player
end

--- For read-modify-write helpers: a value computed from a cached field and written back would
--- undo a change made since the entry was stored.
local function freshPlayer(source)
    ForgetCachedPlayer(source)
    return modules.GetPlayer(source)
end

-- Where each event was confirmed in the framework source (all pass the player's server id first):
--   es_extended 1.10.10, 1.12.4, 1.16.3: playerLoaded, playerDropped, playerLogout, setJob,
--     setGroup, set/add/removeAccountMoney, onAdd/onRemoveInventoryItem; 1.16.3 also the two
--     *Cleared events
--   qb-core 1.3.0: OnPlayerUpdated (every change, keyed), OnMoneyChange, OnPlayerUnload,
--     PlayerLoaded; 2023-12 and 2024-11 builds: OnMoneyChange, OnJobUpdate, OnGangUpdate,
--     OnPlayerUnload, PlayerLoaded, and SetPlayerData on every change (handled below)
for _, eventName in ipairs({
    "esx:setJob", "esx:setGroup",
    "esx:setAccountMoney", "esx:addAccountMoney", "esx:removeAccountMoney",
    "esx:onAddInventoryItem", "esx:onRemoveInventoryItem",
    "esx:playerInventoryCleared", "esx:playerLoadoutCleared",
    "QBCore:Server:OnPlayerUpdated", "QBCore:Server:OnMoneyChange",
    "QBCore:Server:OnJobUpdate", "QBCore:Server:OnGangUpdate",
}) do
    AddEventHandler(eventName, function(playerId) ForgetCachedPlayer(playerId) end)
end

AddEventHandler("esx:setGroup", function(playerId)
    local s = sessionCache[tonumber(playerId)]
    if s then s.group = nil end
end)

for _, eventName in ipairs({ "esx:playerLogout", "esx:playerDropped", "QBCore:Server:OnPlayerUnload" }) do
    AddEventHandler(eventName, function(playerId) markUnloading(playerId, true) end)
end

AddEventHandler("esx:playerLoaded", function(playerId) markUnloading(playerId, false) end)

AddEventHandler("QBCore:Server:PlayerLoaded", function(player)
    if type(player) == "table" and type(player.PlayerData) == "table" then
        markUnloading(player.PlayerData.source, false)
    end
end)

-- qb-core before 1.3 announces every change only here, with the whole PlayerData
AddEventHandler("QBCore:Player:SetPlayerData", function(data)
    if type(data) == "table" then ForgetCachedPlayer(data.source) end
end)

-- Disconnected: the id is free for the next player, who will load fresh
AddEventHandler("playerDropped", function()
    markUnloading(source, false)
end)

-- A restarted framework invalidates every function reference held here
local function clearOnFramework(resourceName)
    if resourceName == "es_extended" or resourceName == "qb-core" or resourceName == Utils.Framework then
        playerCache = {}
        sessionCache = {}
        srcByIdentifier = {}
        unloading = {}
    end
end
AddEventHandler("onResourceStop", clearOnFramework)
AddEventHandler("onResourceStart", clearOnFramework)

---@param identifier string The players identifier
modules.GetPlayerFromIdentifier = function(identifier)
    if Utils.Framework == "es_extended" then
        return Utils.FrameworkObject.GetPlayerFromIdentifier(identifier)
    elseif Utils.Framework == "qb-core" then
        return Utils.FrameworkObject.Functions.GetPlayerByCitizenId(identifier)
    end
end

---@param charId string The players character id
modules.GetPlayerFromCharacterId = function(charId)
    if Utils.Framework == "es_extended" then
        return Utils.FrameworkObject.GetPlayerFromCharacterId(charId)
    elseif Utils.Framework == "qb-core" then
        return Utils.FrameworkObject.Functions.GetPlayerByCitizenId(charId)
    end
end

---@param source number The players server id
modules.GetIdentifier = function(source)
    local src = tonumber(source)
    local known = sessionValue(src, "identifier")
    if known then return known end

    local identifier
    if Utils.Framework == "es_extended" then
        local player = modules.GetPlayer(source)
        if not player then return nil end
        identifier = player.identifier
    elseif Utils.Framework == "qb-core" then
        local player = modules.GetPlayer(source)
        if not player then return nil end
        identifier = player.PlayerData.citizenid
    end
    rememberSession(src, "identifier", identifier)
    return identifier
end

--- Server id of the online player whose character has this identifier (the value GetIdentifier
--- returns), or nil. For scripts that keep identifiers and look for their owner: one call here
--- instead of a GetIdentifier per online player from the calling resource.
---@param identifier string
---@return number|nil
modules.GetSourceFromIdentifier = function(identifier)
    if type(identifier) ~= "string" or identifier == "" then return nil end
    local src = srcByIdentifier[identifier]
    if src and sessionValue(src, "identifier") == identifier then return src end
    for _, id in ipairs(GetPlayers()) do
        local s = tonumber(id)
        if s and modules.GetIdentifier(s) == identifier then return s end
    end
    return nil
end

---@param source number The players server id
modules.GetPlayerNameBySource = function(source)
    if Utils.Framework == "es_extended" then
        local player = modules.GetPlayer(source)
        if not player then return nil end
        return player.getName()
    elseif Utils.Framework == "qb-core" then
        local player = modules.GetPlayer(source)
        if not player then return nil end
        return player.PlayerData.charinfo.firstname .. " " .. player.PlayerData.charinfo.lastname
    else
        return GetPlayerName(source)
    end
end

--- Character sheet fields of an online player. `dob` is the framework's stored string
--- (qb-core charinfo.birthdate, es_extended dateofbirth); `gender` is "male" or "female",
--- nil when the framework does not store it. nil on standalone or when not loaded.
---@param source number The players server id
---@return { firstname: string?, lastname: string?, dob: string?, gender: string? }|nil
modules.GetCharacterInfo = function(source)
    local player = modules.GetPlayer(source)
    if not player then return nil end
    if Utils.Framework == "es_extended" then
        -- Untested: ESX is not installed on the dev server. ESX Legacy keeps the identity
        -- columns in xPlayer variables (xPlayer.get).
        if type(player.get) ~= "function" then return nil end
        local sex = player.get("sex")
        local gender = nil
        if sex == "m" or sex == "male" then gender = "male" elseif sex == "f" or sex == "female" then gender = "female" end
        return {
            firstname = player.get("firstName") or player.get("firstname"),
            lastname = player.get("lastName") or player.get("lastname"),
            dob = player.get("dateofbirth"),
            gender = gender,
        }
    elseif Utils.Framework == "qb-core" then
        local info = player.PlayerData and player.PlayerData.charinfo
        if type(info) ~= "table" then return nil end
        local g = tonumber(info.gender)
        local gender = nil
        if g == 0 then gender = "male" elseif g == 1 then gender = "female" end
        return {
            firstname = info.firstname,
            lastname = info.lastname,
            dob = info.birthdate,
            gender = gender,
        }
    end
end

local function trim(s)
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

--- Registered owner of a plate from the framework's vehicle table (qb-core player_vehicles,
--- es_extended owned_vehicles). Plates are compared trimmed. Returns { name, identifier },
--- false when no row matches (not player-owned), nil on standalone or when the database
--- did not answer.
---@param plate string
---@return { name: string, identifier: string }|false|nil
modules.GetVehicleOwner = function(plate)
    if type(plate) ~= "string" then return nil end
    plate = trim(plate)
    if plate == "" then return false end
    if Utils.Framework == "qb-core" then
        local rows = modules.ExecuteSql("SELECT v.citizenid AS id, p.charinfo AS charinfo FROM player_vehicles v LEFT JOIN players p ON p.citizenid = v.citizenid WHERE TRIM(v.plate) = ? LIMIT 1", { plate })
        if rows == nil then return nil end
        local row = rows[1]
        if not row then return false end
        local info = row.charinfo
        if type(info) == "string" then info = json.decode(info) end
        local name = type(info) == "table" and trim((info.firstname or "") .. " " .. (info.lastname or "")) or ""
        return { name = name ~= "" and name or tostring(row.id), identifier = tostring(row.id) }
    elseif Utils.Framework == "es_extended" then
        -- Untested: ESX is not installed on the dev server.
        local rows = modules.ExecuteSql("SELECT v.owner AS id, u.firstname AS firstname, u.lastname AS lastname FROM owned_vehicles v LEFT JOIN users u ON u.identifier = v.owner WHERE TRIM(v.plate) = ? LIMIT 1", { plate })
        if rows == nil then return nil end
        local row = rows[1]
        if not row then return false end
        local name = trim((row.firstname or "") .. " " .. (row.lastname or ""))
        return { name = name ~= "" and name or tostring(row.id), identifier = tostring(row.id) }
    end
end

local function standaloneJobEntry(settings, name, grade, onDuty)
    local job = type(settings.Jobs) == "table" and settings.Jobs[name] or nil
    if type(job) ~= "table" then job = {} end
    local grades = type(job.grades) == "table" and job.grades or {}
    grade = tonumber(grade) or 0

    return {
        name = name,
        label = job.label or name,
        grade = grade,
        gradeLabel = grades[grade],
        onDuty = onDuty,
    }
end

--- Job of a player on a server without a framework, from ServerConfig.Standalone.
--- nil when the source is "none" (the default) or the player has no job there.
---@param source number The players server id
local function standaloneJob(source)
    local settings = ServerConfig and ServerConfig.Standalone
    if type(settings) ~= "table" then return nil end

    local mode = settings.JobSource or "none"
    local onDuty = settings.DefaultOnDuty ~= false

    if mode == "ace" then
        local names = {}
        for name in pairs(settings.Jobs or {}) do names[#names + 1] = name end
        table.sort(names)

        for i = 1, #names do
            local name = names[i]
            if IsPlayerAceAllowed(source, ("aty_lib.job.%s"):format(name)) then
                local grade = 0
                local def = settings.Jobs[name]
                for g in pairs(type(def) == "table" and type(def.grades) == "table" and def.grades or {}) do
                    g = tonumber(g)
                    if g and g > grade and IsPlayerAceAllowed(source, ("aty_lib.job.%s.%d"):format(name, g)) then
                        grade = g
                    end
                end
                return standaloneJobEntry(settings, name, grade, onDuty)
            end
        end
        return nil
    elseif mode == "identifiers" then
        local identifier = GetPlayerIdentifierByType(source, settings.IdentifierType or Config.LicenseType)
        if not identifier then return nil end
        local assigned = settings.Identifiers and settings.Identifiers[identifier]
        if type(assigned) ~= "table" or type(assigned.job) ~= "string" then return nil end
        return standaloneJobEntry(settings, assigned.job, assigned.grade, onDuty)
    elseif mode == "export" then
        local target = settings.Export or {}
        if type(target.resource) ~= "string" or type(target.name) ~= "string"
            or GetResourceState(target.resource) ~= "started" then
            return nil
        end
        local ok, job = pcall(function()
            return exports[target.resource][target.name](source)
        end)
        if not ok then
            print(("^1[aty_lib] Standalone job export %s:%s failed: %s^7"):format(target.resource, target.name, tostring(job)))
            return nil
        end
        if type(job) ~= "table" or type(job.name) ~= "string" then return nil end
        local onDutyValue = nil
        if type(job.onDuty) == "boolean" then onDutyValue = job.onDuty end
        return {
            name = job.name,
            label = job.label,
            grade = tonumber(job.grade) or 0,
            gradeLabel = job.gradeLabel,
            onDuty = onDutyValue,
        }
    end

    return nil
end

--- Normalised job of a loaded character, the same shape on every framework:
--- { name = string, label = string|nil, grade = number, gradeLabel = string|nil, onDuty = boolean|nil }
--- nil when the player or character is not loaded, or on a framework this bridge does not know.
---@param source number The players server id
modules.GetPlayerJob = function(source)
    if Utils.Framework == "es_extended" then
        -- Untested: ESX is not installed on the dev server. Field names follow the ESX
        -- Legacy docs for xPlayer.getJob(): name, label, grade (number), grade_label.
        -- onDuty only exists on newer ESX Legacy builds, so it stays nil where it is absent.
        local player = modules.GetPlayer(source)
        if not player then return nil end
        local job = player.getJob()
        if not job then return nil end

        local onDuty = nil
        if type(job.onDuty) == "boolean" then onDuty = job.onDuty end

        return {
            name = job.name,
            label = job.label,
            grade = tonumber(job.grade) or 0,
            gradeLabel = job.grade_label,
            onDuty = onDuty,
        }
    elseif Utils.Framework == "qb-core" then
        -- Qbox lands here too when it is detected through its qb-core compatibility name.
        local player = modules.GetPlayer(source)
        if not player then return nil end
        local job = player.PlayerData.job
        if not job then return nil end

        local grade = type(job.grade) == "table" and job.grade or {}

        return {
            name = job.name,
            label = job.label,
            grade = tonumber(grade.level) or 0,
            gradeLabel = grade.name,
            onDuty = job.onduty == true,
        }
    elseif IsFrameworkAbsent and IsFrameworkAbsent() then
        return standaloneJob(source)
    end
end

--- Framework admin permission: the same system the framework's own command registration
--- checks. qb-core: the permission levels of QBCore.Commands.Add ('god', 'admin', 'mod' in
--- QBCore.Config.Server.Permissions), asked through QBCore.Functions.HasPermission.
--- es_extended: the player's group (xPlayer.getGroup()), which ESX.RegisterCommand checks.
--- `levels` is one level/group name or a list of them; true when the player holds any.
--- nil when the framework cannot answer (unknown framework, ESX character not loaded, a
--- qb-core build without HasPermission, empty `levels`), so the caller can fall back to its
--- own check (for example an ACE permission).
---@param source number The players server id
---@param levels string|string[] Permission level(s) (qb-core) or group(s) (es_extended)
---@return boolean|nil
modules.HasPermission = function(source, levels)
    if type(levels) == "string" then levels = { levels } end
    if type(levels) ~= "table" or next(levels) == nil then return nil end

    if Utils.Framework == "es_extended" then
        -- Untested: ESX is not installed on the dev server. xPlayer.getGroup() returns
        -- xPlayer.group (esx_core, es_extended/server/classes/player.lua).
        local src = tonumber(source)
        local group = sessionValue(src, "group")
        if not group then
            local player = modules.GetPlayer(source)
            -- Nil checks, not type(): a function that crossed a resource boundary (the framework
            -- object and its players) is a callable funcref table, so type() says "table".
            if not player or player.getGroup == nil then return nil end
            group = player.getGroup()
            if type(group) ~= "string" then return nil end
            rememberSession(src, "group", group)
        end
        for _, level in pairs(levels) do
            if level == group then return true end
        end
        return false
    elseif Utils.Framework == "qb-core" then
        -- QBCore.Functions.HasPermission(source, string|table): true when the player has the
        -- ACE of any listed level (qb-core adds `add_ace qbcore.<level> <level> allow` at start;
        -- players get levels through `add_principal ... qbcore.<level>`).
        local functions = Utils.FrameworkObject and Utils.FrameworkObject.Functions
        if not functions or functions.HasPermission == nil then return nil end
        return functions.HasPermission(source, levels) == true
    end

    return nil
end

-- Player needs (hunger, thirst, stress) on the framework's own 0-100 scale.
local NEED_KEYS = { "hunger", "thirst", "stress" }

local function clampNeed(n)
    if n ~= n then return 0 end
    return math.max(0, math.min(100, n))
end

--- Current needs of a loaded character: { hunger = number, thirst = number, stress = number }
--- (0-100, a missing value is nil). qb-core reads the player's metadata. nil on es_extended
--- (esx_status keeps the values on the client) and when the player is not loaded.
---@param source number The players server id
---@return table|nil
modules.GetPlayerNeeds = function(source)
    if Utils.Framework ~= "qb-core" then return nil end
    local player = modules.GetPlayer(source)
    if not player or not player.PlayerData then return nil end
    local meta = player.PlayerData.metadata or {}
    local out = {}
    for _, key in ipairs(NEED_KEYS) do out[key] = tonumber(meta[key]) end
    return out
end

--- Changes a loaded character's needs by the given POINTS (0-100 scale; negative takes
--- away): `deltas = { hunger = 10, thirst = 5, stress = -3 }`, unknown keys are ignored.
--- qb-core (Qbox through its qb-core name): metadata through SetMetaData (SetMetadata on
--- builds that renamed it), clamped 0-100, and the qb-hud events that show the change
--- (hud:client:UpdateNeeds / hud:client:UpdateStress, the same ones qb-smallresources and
--- qb-hud send). Returns the new values.
--- es_extended: hunger / thirst through esx_status (esx_status:add / esx_status:remove,
--- 1,000,000 = 100); stress is left alone (no standard ESX stress status). Returns true.
--- nil when the player is not loaded, nothing valid was given, or the framework is unknown.
---@param source number The players server id
---@param deltas table
---@return table|boolean|nil
modules.AddPlayerNeeds = function(source, deltas)
    if type(deltas) ~= "table" then return nil end
    local given = {}
    for _, key in ipairs(NEED_KEYS) do
        local n = tonumber(deltas[key])
        if n and n == n and n ~= 0 and n ~= math.huge and n ~= -math.huge then given[key] = n end
    end
    if next(given) == nil then return nil end

    if Utils.Framework == "qb-core" then
        -- fresh, not cached: the new value is computed from the current one
        local player = freshPlayer(source)
        if not player or not player.PlayerData or not player.Functions then return nil end
        -- nil checks, not type(): framework functions can arrive as callable funcref tables
        local set = player.Functions.SetMetaData
        if set == nil then set = player.Functions.SetMetadata end
        if set == nil then return nil end
        local meta = player.PlayerData.metadata or {}
        local out = {}
        for _, key in ipairs(NEED_KEYS) do
            if given[key] then
                out[key] = clampNeed((tonumber(meta[key]) or 0) + given[key])
                set(key, out[key])
            else
                out[key] = tonumber(meta[key])
            end
        end
        if given.hunger or given.thirst then
            TriggerClientEvent("hud:client:UpdateNeeds", source, out.hunger or 0, out.thirst or 0)
        end
        if given.stress then
            TriggerClientEvent("hud:client:UpdateStress", source, out.stress or 0)
        end
        ForgetCachedPlayer(source)
        return out
    elseif Utils.Framework == "es_extended" then
        -- Untested: ESX is not installed on the dev server. esx_status counts to 1,000,000.
        for _, key in ipairs({ "hunger", "thirst" }) do
            local n = given[key]
            if n then
                TriggerClientEvent(n > 0 and "esx_status:add" or "esx_status:remove", source, key, math.floor(math.abs(n) * 10000))
            end
        end
        return true
    end

    return nil
end

-- Data Functions
RegisterStashData = {
    ["ox_inventory"] = function(id, label, slots, weight, owner)
        return exports.ox_inventory:RegisterStash(id, label, slots, weight, owner)
    end,
    -- aty_inventory ships the ox `RegisterStash` signature verbatim (doc §6) under its
    -- own resource name, so it takes the exact same call as the ox_inventory branch above.
    ["aty_inventory"] = function(id, label, slots, weight, owner)
        return exports.aty_inventory:RegisterStash(id, label, slots, weight, owner)
    end,
    ["qs-inventory"] = function(id, slots, weight)
        return exports['qs-inventory']:RegisterStash(id, slots, weight)
    end,
}

--[[
    Shops: a script's own item list sold through the inventory's NATIVE shop, the inventory charging the
    player. `data` = { label, items = { { name, price } }, coords = vector3|nil } (stock unlimited). Only
    inventories whose prices stay on the server are bridged; the ones that take the price from the client
    (qb-inventory 1.x / ps-inventory's client event, esx_inventoryhud) and codem-inventory (shops only from
    its config) are not: RegisterShop answers false there.
    Opening: RegisterShop's caller asks the server side first (OpenShopData: the inventory opens it for
    the player and it answers true); otherwise the client opens it (client/modules.lua OpenShop).
]]
local UNLIMITED = 99999

local function shopItems(data, map)
    local out = {}
    for _, item in ipairs(type(data.items) == "table" and data.items or {}) do
        if type(item.name) == "string" and tonumber(item.price) then out[#out + 1] = map(item.name, math.floor(tonumber(item.price))) end
    end
    return out
end

local function qbStyleShop(resource)
    return function(name, data)
        local items = shopItems(data, function(item, price) return { name = item, price = price, amount = UNLIMITED } end)
        return exports[resource]:CreateShop({ name = name, label = data.label or name, coords = data.coords, items = items }) ~= false
    end
end

RegisterShopData = {
    ["ox_inventory"] = function(name, data)
        local items = shopItems(data, function(item, price) return { name = item, price = price } end)
        exports.ox_inventory:RegisterShop(name, { name = data.label or name, inventory = items, locations = data.coords and { data.coords } or nil })
        return true
    end,
    -- aty_inventory opens a shop at a registered location from its own open key / openInventory('shop')
    ["aty_inventory"] = function(name, data)
        local items = shopItems(data, function(item, price) return { name = item, price = price } end)
        exports.aty_inventory:RegisterShop(name, { name = data.label or name, inventory = items, locations = data.coords and { data.coords } or {} })
        return true
    end,
    -- qb-inventory 2.x only (CreateShop / OpenShop); 1.x has no server shop and takes prices from the client
    ["qb-inventory"] = qbStyleShop("qb-inventory"),
    ["ps-inventory"] = qbStyleShop("ps-inventory"),
    ["qs-inventory"] = function(name, data)
        local items = shopItems(data, function(item, price) return { name = item, price = price, amount = UNLIMITED } end)
        exports["qs-inventory"]:CreateShop({ name = name, label = data.label or name, coords = data.coords, account = "money", items = items })
        return true
    end,
    ["ak47_inventory"] = function(name, data)
        local items = shopItems(data, function(item, price) return { item = item, buyPrice = price, stock = -1 } end)
        exports["ak47_inventory"]:CreateShop(name, data.label or name, items, "money")
        return true
    end,
}
RegisterShopData["ak47_qb_inventory"] = RegisterShopData["ak47_inventory"]

OpenShopData = {
    ["qb-inventory"] = function(source, name) exports["qb-inventory"]:OpenShop(source, name) return true end,
    ["ps-inventory"] = function(source, name) exports["ps-inventory"]:OpenShop(source, name) return true end,
    ["qs-inventory"] = function(source, name) return exports["qs-inventory"]:OpenShop(source, name) ~= false end,
    ["ak47_inventory"] = function(source, name) exports["ak47_inventory"]:OpenInventory(source, name) return true end,
}
OpenShopData["ak47_qb_inventory"] = OpenShopData["ak47_inventory"]

--[[
    Who may open a stash BY NAME through the client's OpenStash.

    `aty_lib:server:OpenStash` is a net event: the client names the stash, so a
    modified client can name any id it knows. A resource that owns a family of
    stash ids registers a checker for their prefix:
        exports.aty_lib:RegisterStashAccess("my_script_", function(source, stashId) return true/false end)
    The checker of the longest matching prefix must return true, or the open is
    refused (an error refuses too). Ids no checker covers open as before. On
    aty_inventory, its own RegisterStashAccess checkers are asked as well.
    A checker is dropped when the resource that registered it stops.
]]
local stashAccess = {}    -- prefix -> { prefix, check, resource }
local stashWarnedAt = {}  -- "<src>|<prefix>" -> os.time() of the last refusal line

local function stashAccessFor(id)
    local best
    for prefix, entry in pairs(stashAccess) do
        if (not best or #prefix > #best.prefix) and id:sub(1, #prefix) == prefix then best = entry end
    end
    return best
end

exports("RegisterStashAccess", function(prefix, check)
    -- `check` comes from another resource as a function reference (a callable table): test it with ~= nil
    if type(prefix) ~= "string" or prefix == "" or check == nil then return false end
    local resource = GetInvokingResource() or GetCurrentResourceName()
    local held = stashAccess[prefix]
    if held and held.resource ~= resource and GetResourceState(held.resource) == "started" then
        print(("^3[aty_lib]^7 RegisterStashAccess: %s tried to replace the checker of %s for \"%s\""):format(resource, held.resource, prefix))
        return false
    end
    stashAccess[prefix] = { prefix = prefix, check = check, resource = resource }
    return true
end)

exports("UnregisterStashAccess", function(prefix)
    local held = type(prefix) == "string" and stashAccess[prefix]
    if not held or held.resource ~= (GetInvokingResource() or GetCurrentResourceName()) then return false end
    stashAccess[prefix] = nil
    return true
end)

AddEventHandler("onResourceStop", function(resource)
    for prefix, entry in pairs(stashAccess) do
        if entry.resource == resource then stashAccess[prefix] = nil end
    end
end)

AddEventHandler("playerDropped", function()
    local p = tostring(source) .. "|"
    for key in pairs(stashWarnedAt) do
        if key:sub(1, #p) == p then stashWarnedAt[key] = nil end
    end
end)

local function clientMayOpenStash(src, id)
    local entry = stashAccessFor(id)
    if entry then
        local ok, allowed = pcall(entry.check, src, id)
        if not (ok and allowed == true) then
            local key = ("%s|%s"):format(src, entry.prefix)
            local now = os.time()
            if not stashWarnedAt[key] or now - stashWarnedAt[key] >= 60 then
                stashWarnedAt[key] = now
                local named, name = pcall(GetPlayerName, src)
                print(("^3[aty_lib]^7 OpenStash: player %s (%s) was refused stash %s by the access check of %s%s"):format(
                    src, named and tostring(name) or "?", id, entry.resource, ok and "" or (" (checker error: " .. tostring(allowed) .. ")")))
            end
            return false
        end
    end
    if Utils.InventoryName == "aty_inventory" then
        -- aty_inventory answers from its own checkers and logs its refusals. A build
        -- without CanClientOpenStash raises "no such export": allowed, as before.
        local ok, allowed = pcall(function() return exports.aty_inventory:CanClientOpenStash(src, id) end)
        if ok and allowed == false then return false end
    end
    return true
end

RegisterNetEvent("aty_lib:server:OpenStash", function(id, options)
    local src = source
    if type(id) ~= "string" or id == "" then return end
    if type(options) ~= "table" then options = {} end
    if Utils.InventoryName == "qb-inventory" or Utils.InventoryName == "ps-inventory" or Utils.InventoryName == "aty_inventory" then
        if not clientMayOpenStash(src, id) then return end
        local data = { label = id, maxweight = options.weight, slots = options.slots }
        exports[Utils.InventoryName]:OpenInventory(src, id, data)
    end
end)

AddItemData = {
    ["esx_inventoryhud"] = function(source, item, count)
        local xPlayer = modules.GetPlayer(source)
        if not xPlayer then return false end
        return xPlayer.addInventoryItem(item, count)
    end,
    ["qb-inventory"] = function(source, item, count, metadata, slot)
        return exports["qb-inventory"]:AddItem(source, item, count, slot, metadata)
    end,
    ["gfx-inventory"] = function(source, item, count, metadata, slot)
        return exports["gfx-inventory"]:AddItem(source, "inventory", item, count)
    end,
    ["ox_inventory"] = function(source, item, count, metadata, slot)
        local success, response = exports["ox_inventory"]:AddItem(tonumber(source), item, count, metadata, slot)
        if not success then
            print(("^1[aty_lib] ox_inventory AddItem failed: %s^7"):format(response))
        end
        return success, response
    end,
    -- Same ox-flavoured signature and success/response shape (doc §6), own resource name.
    ["aty_inventory"] = function(source, item, count, metadata, slot)
        local success, response = exports["aty_inventory"]:AddItem(tonumber(source), item, count, metadata, slot)
        if not success then
            print(("^1[aty_lib] aty_inventory AddItem failed: %s^7"):format(response))
        end
        return success, response
    end,
    ["codem-inventory"] = function(source, item, count, metadata, slot)
        return exports["codem-inventory"]:AddItem(source, item, count, slot, metadata)
    end,
    ["qs-inventory"] = function(source, item, count, metadata, slot)
        return exports["qs-inventory"]:AddItem(source, item, count, slot, metadata)
    end,
    ["ps-inventory"] = function(source, item, count, metadata, slot)
        return exports["ps-inventory"]:AddItem(source, item, count, slot, metadata)
    end,
    ["tgiann-inventory"] = function(source, item, count, metadata, slot)
        return exports["tgiann-inventory"]:AddItem(source, item, count, slot, metadata)
    end,
    ["origen_inventory"] = function(source, item, count, metadata, slot)
        return exports["origen_inventory"]:addItem(source, item, count, slot, metadata)
    end,
}

GetItemCountData = {
    ["esx_inventoryhud"] = function(source, item)
        local xPlayer = modules.GetPlayer(source)
        if not xPlayer then return 0 end
        return xPlayer.getInventoryItem(item).count
    end,
    ["qb-inventory"] = function(source, item)
        return exports["qb-inventory"]:GetItemCount(source, item)
    end,
    ["gfx-inventory"] = function(source, item)
        local item = exports["gfx-inventory"]:GetItemByName(source, "inventory", item)
        return item and item.count or 0
    end,
    ["ox_inventory"] = function(source, item)
        return exports["ox_inventory"]:GetItemCount(source, item)
    end,
    ["aty_inventory"] = function(source, item)
        return exports["aty_inventory"]:GetItemCount(source, item)
    end,
    ["codem-inventory"] = function(source, item)
        return exports["codem-inventory"]:GetItemsTotalAmount(source, item)
    end,
    ["qs-inventory"] = function(source, item)
        return exports["qs-inventory"]:GetItemTotalAmount(source, item)
    end,
    ["ps-inventory"] = function(source, item)
        return exports["ps-inventory"]:GetItemByName(source, item).amount
    end,
    ["tgiann-inventory"] = function(source, item)
        return exports["tgiann-inventory"]:GetItemCount(source, item)
    end,
    ["origen_inventory"] = function(source, item)
        return exports["origen_inventory"]:getItemCount(source, item)
    end,
}

GetItemData = {
    ["esx_inventoryhud"] = function(source, item)
        local xPlayer = modules.GetPlayer(source)
        if not xPlayer then return nil end
        return xPlayer.getInventoryItem(item)
    end,
    ["qb-inventory"] = function(source, item)
        return exports["qb-inventory"]:GetItemByName(source, item)
    end,
    ["gfx-inventory"] = function(source, item)
        return exports["gfx-inventory"]:GetItemByName(source, "inventory", item)
    end,
    ["ox_inventory"] = function(source, item)
        return exports["ox_inventory"]:GetSlotWithItem(source, item)
    end,
    ["aty_inventory"] = function(source, item)
        return exports["aty_inventory"]:GetSlotWithItem(source, item)
    end,
    ["codem-inventory"] = function(source, item)
        return exports["codem-inventory"]:GetItemByName(source, item)
    end,
    ["tgiann-inventory"] = function(source, item)
        return exports["tgiann-inventory"]:GetItemByName(source, item)
    end,
}

RemoveItemData = {
    ["esx_inventoryhud"] = function(source, item, count)
        local xPlayer = modules.GetPlayer(source)
        if not xPlayer then return false end
        return xPlayer.removeInventoryItem(item, count)
    end,
    ["qb-inventory"] = function(source, item, count, metadata, slot)
        return exports["qb-inventory"]:RemoveItem(source, item, count, slot, metadata)
    end,
    ["gfx-inventory"] = function(source, item, count, metadata, slot)
        return exports["gfx-inventory"]:RemoveItem(source, "inventory", item, count)
    end,
    ["ox_inventory"] = function(source, item, count, metadata, slot)
        return exports["ox_inventory"]:RemoveItem(source, item, count, metadata, slot)
    end,
    ["aty_inventory"] = function(source, item, count, metadata, slot)
        return exports["aty_inventory"]:RemoveItem(source, item, count, metadata, slot)
    end,
    ["codem-inventory"] = function(source, item, count, metadata, slot)
        return exports["codem-inventory"]:RemoveItem(source, item, count, slot, metadata)
    end,
    ["qs-inventory"] = function(source, item, count, metadata, slot)
        return exports["qs-inventory"]:RemoveItem(source, item, count, slot, metadata)
    end,
    ["ps-inventory"] = function(source, item, count, metadata, slot)
        return exports["ps-inventory"]:RemoveItem(source, item, count, slot, metadata)
    end,
    ["tgiann-inventory"] = function(source, item, count, metadata, slot)
        return exports["tgiann-inventory"]:RemoveItem(source, item, count, slot, metadata)
    end,
    ["origen_inventory"] = function(source, item, count, metadata, slot)
        return exports["origen_inventory"]:removeItem(source, item, count, slot, metadata)
    end,
}

GetInventoryData = {
    ["esx_inventoryhud"] = function(source)
        local xPlayer = modules.GetPlayer(source)
        if not xPlayer then return nil end
        return xPlayer.getInventory()
    end,
    ["qb-inventory"] = function(source)
        local player = modules.GetPlayer(source)
        if not player then return nil end
        return player.PlayerData.items
    end,
    ["gfx-inventory"] = function(source)
        return exports["gfx-inventory"]:GetInventory(source, "inventory")
    end,
    ["ox_inventory"] = function(source)
        return exports["ox_inventory"]:GetInventoryItems(source)
    end,
    ["aty_inventory"] = function(source)
        return exports["aty_inventory"]:GetInventoryItems(source)
    end,
    ["codem-inventory"] = function(source)
        local identifier = type(source) == "string" and source or nil
        return exports["codem-inventory"]:GetInventory(identifier, source)
    end,
    ["qs-inventory"] = function(source)
        return exports["qs-inventory"]:GetInventory(source)
    end,
    ["ps-inventory"] = function(source)
        local identifier = modules.GetIdentifier(source)
        return exports["ps-inventory"]:LoadInventory(source, identifier)
    end,
    ["tgiann-inventory"] = function(source)
        return exports["tgiann-inventory"]:GetPlayerItems(source)
    end,
    ["origen_inventory"] = function(source)
        return exports["origen_inventory"]:getItems(source)
    end
}

HasItemData = {
    ["esx_inventoryhud"] = function(source, item, count)
        local xPlayer = modules.GetPlayer(source)
        if not xPlayer then return false end
        return xPlayer.getInventoryItem(item).count >= count
    end,
    ["qb-inventory"] = function(source, item, count)
        return exports["qb-inventory"]:HasItem(source, item, count)
    end,
    ["gfx-inventory"] = function(source, item, count)
        local item = exports["gfx-inventory"]:GetItemByName(source, "inventory", item)
        return item and item.count >= count or false
    end,
    ["ox_inventory"] = function(source, item, count)
        return exports["ox_inventory"]:GetItemCount(source, item) >= count
    end,
    ["aty_inventory"] = function(source, item, count)
        return exports["aty_inventory"]:GetItemCount(source, item) >= count
    end,
    ["codem-inventory"] = function(source, item, count)
        return exports["codem-inventory"]:HasItem(source, item, count)
    end,
    ["qs-inventory"] = function(source, item, count)
        return exports["qs-inventory"]:GetItemTotalAmount(source, item) >= count
    end,
    ["ps-inventory"] = function(source, item, count)
        return exports["ps-inventory"]:GetItemByName(source, item).amount >= count
    end,
    ["tgiann-inventory"] = function(source, item, count)
        return exports["tgiann-inventory"]:HasItem(source, item, count)
    end,
    ["origen_inventory"] = function(source, item, count)
        return exports["origen_inventory"]:getItemCount(source, item) >= count
    end
}

SetMetadataData = {
    ["qb-inventory"] = function(source, item, metadata, slot)
        return exports["qb-inventory"]:SetItemData(source, item, "info", metadata)
    end,
    ["ox_inventory"] = function(source, item, metadata, slot)
        if not slot then
            print("^1[aty_lib] SetItemMetadata failed: slot is nil for item " .. tostring(item) .. "^7")
            return false
        end
        return exports["ox_inventory"]:SetMetadata(tonumber(source), slot, metadata)
    end,
    ["aty_inventory"] = function(source, item, metadata, slot)
        if not slot then
            print("^1[aty_lib] SetItemMetadata failed: slot is nil for item " .. tostring(item) .. "^7")
            return false
        end
        return exports["aty_inventory"]:SetMetadata(tonumber(source), slot, metadata)
    end,
    ["codem-inventory"] = function(source, item, metadata, slot)
        return exports["codem-inventory"]:SetItemBySlot(source, slot, metadata)
    end,
    ["qs-inventory"] = function(source, item, metadata, slot)
        return exports["qs-inventory"]:SetMetaData(source, slot, metadata)
    end,
    ["tgiann-inventory"] = function(source, item, metadata, slot)
        return exports["tgiann-inventory"]:UpdateItemMetadata(source, item, slot, metadata)
    end,
}

-- ak47 ships the same inventory under two resource names: ak47_inventory on the ESX
-- build and ak47_qb_inventory on the QBCore one. Their docs use exports['ak47_inventory']
-- on both pages, which cannot hold for the QBCore build - a FiveM export is keyed by the
-- resource name - so bind to whichever one is actually running rather than to the example.
--
-- Signatures taken from docs.menanak47.com (server exports):
--   AddItem(inv, item, amount, slot, info, weight, expiretime)
--   RemoveItem(inv, item, amount, slot, forceRemove)
--   GetAmount(identifier, item, info, strict)
--   GetItem(inv, item, info, strict)
--   GetInventoryItems(identifier)
--   SetItemInfo(identifier, slot, info)
--   CreateInventory(identifier, { label, maxWeight, slots, type })
-- `inv`/`identifier` is documented as "player id or unique inventory identifier", so a
-- player inventory is addressed by the player's server id.
local AK47_INVENTORIES = { 'ak47_inventory', 'ak47_qb_inventory' }

local function ak47(method, ...)
    local res = Utils.InventoryName
    return exports[res][method](exports[res], ...)
end

for _, name in ipairs(AK47_INVENTORIES) do
    AddItemData[name] = function(source, item, count, metadata, slot)
        return ak47('AddItem', source, item, count, slot, metadata)
    end

    RemoveItemData[name] = function(source, item, count, metadata, slot)
        return ak47('RemoveItem', source, item, count, slot)
    end

    GetItemCountData[name] = function(source, item)
        return ak47('GetAmount', source, item) or 0
    end

    GetItemData[name] = function(source, item)
        return ak47('GetItem', source, item)
    end

    HasItemData[name] = function(source, item, count)
        return (ak47('GetAmount', source, item) or 0) >= (count or 1)
    end

    GetInventoryData[name] = function(source)
        return ak47('GetInventoryItems', source)
    end

    SetMetadataData[name] = function(source, item, metadata, slot)
        -- SetItemInfo is slot-based, so without a slot there is nothing to address.
        if not slot then
            print(("^1[aty_lib] SetItemMetadata needs a slot on %s; item %s was left unchanged.^7")
                :format(tostring(Utils.InventoryName), tostring(item)))
            return false
        end

        return ak47('SetItemInfo', source, slot, metadata)
    end

    RegisterStashData[name] = function(id, label, slots, weight, owner)
        return ak47('CreateInventory', id, {
            label = label or id,
            maxWeight = weight or 100000,
            slots = slots or 50,
            type = 'stash',
        })
    end
end

GetMoneyData = {
    ["es_extended"] = function(source, moneyType)
        local xPlayer = modules.GetPlayer(source)
        if not xPlayer then return 0 end

        if moneyType == "cash" then moneyType = "money" end
        if not moneyType then moneyType = "money" end

        return moneyType == "bank" and xPlayer.getAccount("bank").money or xPlayer.getMoney()
    end,
    ["qb-core"] = function(source, moneyType)
        local player = modules.GetPlayer(source)
        if not player then return 0 end

        if moneyType == "money" then moneyType = "cash" end
        if not moneyType then moneyType = "cash" end

        return player.PlayerData.money[moneyType]
    end
}

AddMoneyData = {
    ["es_extended"] = function(source, amount, type)
        local xPlayer = modules.GetPlayer(source)
        if not xPlayer then return false end

        if type == "cash" then type = "money" end
        if not type then type = "money" end

        if type == "money" then
            xPlayer.addMoney(amount)
        elseif type == "bank" then
            xPlayer.addAccountMoney("bank", amount)
        end
    end,
    ["qb-core"] = function(source, amount, type)
        local player = modules.GetPlayer(source)
        if not player then return false end

        if type == "money" then type = "cash" end
        if not type then type = "cash" end

        player.Functions.AddMoney(type, amount)
    end
}

-- Returns true only when the money actually left the account. ESX's removeMoney does not
-- refuse an overdraft and returns nothing, so the balance is checked first; qb-core's
-- RemoveMoney already refuses (DontAllowMinus / MinusLimit) and reports it.
RemoveMoneyData = {
    ["es_extended"] = function(source, amount, type)
        local xPlayer = modules.GetPlayer(source)
        if not xPlayer then return false end

        if type == "cash" then type = "money" end
        if not type then type = "money" end

        if type == "money" then
            if xPlayer.getMoney() < amount then return false end
            xPlayer.removeMoney(amount)
            return true
        elseif type == "bank" then
            local account = xPlayer.getAccount("bank")
            if not account or account.money < amount then return false end
            xPlayer.removeAccountMoney("bank", amount)
            return true
        end
        return false
    end,
    ["qb-core"] = function(source, amount, type)
        local player = modules.GetPlayer(source)
        if not player then return false end

        if type == "money" then type = "cash" end
        if not type then type = "cash" end

        return player.Functions.RemoveMoney(type, amount) == true
    end
}

HasMoneyData = {
    ["es_extended"] = function(source, amount, type)
        local xPlayer = modules.GetPlayer(source)
        if not xPlayer then return false end

        if type == "cash" then type = "money" end
        if not type then type = "money" end

        if type == "money" then
            return xPlayer.getMoney() >= amount
        elseif type == "bank" then
            return xPlayer.getAccount("bank").money >= amount
        end
    end,
    ["qb-core"] = function(source, amount, type)
        local player = modules.GetPlayer(source)
        if not player then return false end

        if type == "money" then type = "cash" end
        if not type then type = "cash" end

        return player.PlayerData.money[type] >= amount
    end
}

-- Society / business accounts --------------------------------------------------------
-- No framework ships one API for these, so the banking scripts are tried in order and
-- the first that answers wins. Add your own banking script here: each entry gets the
-- account name (a job name such as "mechanic") and returns its answer, or nil when it
-- cannot handle the request so the next one is tried.
local function sharedAccount(account)
    local found
    TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. account, function(acc) found = acc end)
    return found
end

SocietyData = {
    {
        name = 'qb-banking',
        get = function(account)
            local acc = exports['qb-banking']:GetAccount(account)
            return acc and tonumber(acc.account_balance) or nil
        end,
        add = function(account, amount, reason)
            local r = exports['qb-banking']:AddMoney(account, amount, reason)
            return r ~= nil and r ~= false and r ~= 0  -- affected rows; 0 is truthy in Lua
        end,
        -- qb-banking's RemoveMoney does not refuse an overdraft, so the balance is checked first.
        remove = function(account, amount, reason)
            local acc = exports['qb-banking']:GetAccount(account)
            if not acc or (tonumber(acc.account_balance) or 0) < amount then return false end
            local r = exports['qb-banking']:RemoveMoney(account, amount, reason)
            return r ~= nil and r ~= false and r ~= 0
        end,
    },
    {
        name = 'qb-management', -- legacy qb-core builds; current qb-management has no money exports
        get = function(account) return tonumber(exports['qb-management']:GetAccount(account)) end,
        add = function(account, amount) exports['qb-management']:AddMoney(account, amount) return true end,
        remove = function(account, amount)
            local balance = tonumber(exports['qb-management']:GetAccount(account)) or 0
            if balance < amount then return false end
            exports['qb-management']:RemoveMoney(account, amount)
            return true
        end,
    },
    {
        name = 'esx_addonaccount',
        get = function(account)
            local acc = sharedAccount(account)
            return acc and tonumber(acc.money) or nil
        end,
        add = function(account, amount)
            local acc = sharedAccount(account)
            if not acc then return nil end
            acc.addMoney(amount)
            return true
        end,
        remove = function(account, amount)
            local acc = sharedAccount(account)
            if not acc then return nil end
            if acc.money < amount then return false end
            acc.removeMoney(amount)
            return true
        end,
    },
}

-- Stored vehicle props -----------------------------------------------------------------
-- Where each framework keeps an owned vehicle's props. Change these if your garage
-- schema renamed the table or columns.
VehiclePropsStore = {
    ["qb-core"]     = { table = 'player_vehicles', props = 'mods',    owner = 'citizenid' },
    ["es_extended"] = { table = 'owned_vehicles',  props = 'vehicle', owner = 'owner' },
}

-- Both of these read Utils.InventoryName. They used to read Utils.Inventory, which is
-- not a field the bridge ever sets, so every branch was dead: GetStashItems always
-- returned {} and ClearStash silently did nothing.
exports("GetStashItems", function(stashId)
    local items = {}
    if Utils.InventoryName == "ox_inventory" then
        local inv = exports.ox_inventory:GetInventoryItems(stashId)
        if inv then
            for k, v in pairs(inv) do
                table.insert(items, v)
            end
        end
    elseif Utils.InventoryName == "aty_inventory" then
        local inv = exports.aty_inventory:GetInventoryItems(stashId)
        if inv then
            for k, v in pairs(inv) do
                table.insert(items, v)
            end
        end
    elseif Utils.InventoryName == "qs-inventory" then
        items = exports['qs-inventory']:GetStashItems(stashId) or {}
    elseif Utils.InventoryName == "codem-inventory" then
        items = exports['codem-inventory']:GetStashItems(stashId) or {}
    elseif Utils.InventoryName == "qb-inventory" then
        -- This usually requires DB fetch or qb-inventory get stash
        -- As a fallback we return empty
    end
    return items
end)

-- qb-inventory moved its stash storage: current builds keep stashes in `inventories`
-- (identifier, items) and ship a migrate.sql that copies out of the old `stashitems`.
-- ClearStash only knew the legacy name, so on any modern install every call failed with
-- "Table 'db.stashitems' doesn't exist" and the stash was left untouched. Resolve which
-- one this database actually has, once, rather than guessing.
local stashTable = nil

local function resolveStashTable()
    if stashTable ~= nil then return stashTable end

    local rows = modules.ExecuteSql([[
        SELECT TABLE_NAME FROM information_schema.TABLES
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN ('inventories', 'stashitems')
    ]])

    -- nil means the driver never answered - distinct from "no such tables". Leave the
    -- cache unset so the next call retries instead of remembering a non-answer.
    if type(rows) ~= "table" then return nil end

    local found = {}
    for i = 1, #rows do
        local name = rows[i].TABLE_NAME or rows[i].table_name
        if name then found[name] = true end
    end

    if found['inventories'] then
        stashTable = 'inventories'
    elseif found['stashitems'] then
        stashTable = 'stashitems'
    else
        stashTable = false
    end

    return stashTable
end

exports("ClearStash", function(stashId)
    if Utils.InventoryName == "ox_inventory" then
        exports.ox_inventory:ClearInventory('stash', stashId)
    elseif Utils.InventoryName == "aty_inventory" then
        exports.aty_inventory:ClearInventory(stashId)
    elseif Utils.InventoryName == "qs-inventory" then
        exports['qs-inventory']:ClearStash(stashId)
    elseif Utils.InventoryName == "codem-inventory" or Utils.InventoryName == "qb-inventory" then
        -- No clear export on either, so go through the DB. Routed via ExecuteSqlAsync
        -- because the MySQL global only exists on mysql-async servers.
        local target = resolveStashTable()

        if target == 'inventories' then
            modules.ExecuteSqlAsync('DELETE FROM inventories WHERE identifier = ?', { stashId })
        elseif target == 'stashitems' then
            modules.ExecuteSqlAsync('DELETE FROM stashitems WHERE stash = ?', { stashId })
        else
            print(("^1[aty_lib] ClearStash found neither an `inventories` nor a `stashitems` table, so stash '%s' was not cleared.^7"):format(tostring(stashId)))
        end
    end
end)
