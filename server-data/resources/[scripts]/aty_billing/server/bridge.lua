--[[
    Framework bridge.

    aty_lib already wraps players, identity, money and SQL. Job data and society
    accounts are deliberately out of its scope, so this file fills that gap and
    is the only framework-specific place.
]]

Bridge = {}

--[[
    Lazy resolution of aty_lib.

    On a COLD server start, aty_lib's exports / framework object are not ready
    while this file loads. Calling getModules() at file level would crash the
    file, leave Bridge.RegisterCallback undefined, and callbacks.lua would fail
    with "attempt to call a nil value". (A manual `restart` hides this because
    everything is already ready; it only shows on a real boot.)

    So resolution runs in a thread. Callbacks registered during load are kept in
    a local table, so they do not need the bridge at registration time.
]]

local Modules, Utils

Bridge.framework = 'qb' -- replaced with the real value once the bridge is ready
Bridge.ready = false

CreateThread(function()
    -- Wait for aty_lib to start first; calling its exports earlier errors.
    -- Once started, getModules() waits internally for the framework, which is
    -- safe because we are inside our own thread.
    while GetResourceState('aty_lib') ~= 'started' do Wait(500) end

    Modules = exports['aty_lib']:getModules()
    Utils = exports['aty_lib']:getUtils()
    Bridge.framework = Utils.Framework == 'es_extended' and 'esx' or 'qb'
    Bridge.ready = true
end)

--- Waits until the bridge is ready. Call only from inside a coroutine.
local function await()
    while not Modules do Wait(100) end
    return Modules
end

Bridge.Await = await

-- Localization --------------------------------------------------------------

local function locale()
    return Locales[Config.Language] or Locales['en']
end

--- Single-line text (error messages).
--- @return string
function Bridge.L(key, ...)
    local text = locale()[key]
    if type(text) ~= 'string' then return key end
    if select('#', ...) > 0 then return text:format(...) end
    return text
end

--- { title, desc } pair for toasts.
--- @return string title, string desc
function Bridge.L2(key, ...)
    local pair = locale()[key]
    if type(pair) ~= 'table' then return key, '' end
    local desc = pair[2] or ''
    if select('#', ...) > 0 then desc = desc:format(...) end
    return pair[1], desc
end

function Bridge.DayNames()
    return locale().days or Locales['en'].days
end

-- Players ------------------------------------------------------------------

function Bridge.GetPlayer(src)
    return await().GetPlayer(src)
end

function Bridge.GetIdentifier(src)
    return await().GetIdentifier(src)
end

function Bridge.GetName(src)
    return await().GetPlayerNameBySource(src)
end

--- Server IDs of all connected players.
--- @return number[]
function Bridge.GetPlayers()
    local list = {}
    for i = 0, GetNumPlayerIndices() - 1 do
        local id = tonumber(GetPlayerFromIndex(i))
        if id then list[#list + 1] = id end
    end
    return list
end

--- Find the online player's server ID from a persistent identifier.
--- @return number|nil
function Bridge.GetSourceFromIdentifier(identifier)
    if not identifier then return nil end

    -- Newer aty_lib resolves this in one call, against the same GetIdentifier value we
    -- store; older versions lack it, so the per-player loop below stays as the fallback.
    local modules = await()
    if modules.GetSourceFromIdentifier and Utils
        and (Utils.Framework == 'qb-core' or Utils.Framework == 'es_extended') then
        return modules.GetSourceFromIdentifier(identifier)
    end

    for _, id in ipairs(Bridge.GetPlayers()) do
        if Bridge.GetIdentifier(id) == identifier then return id end
    end
    return nil
end

-- Job ---------------------------------------------------------------------

--[[
    Job answers kept for the length of one UI callback.

    Opening the UI asks for the job ~13 times (Validation.Can per capability), and
    every ask copies the whole framework player out of aty_lib. A callback is one
    short request, so its first answer per player serves the rest of it. Keyed by
    the callback's coroutine; code outside a callback always reads fresh.
]]
local jobScope = {}

--- Job info with the same shape on every framework.
--- @return {name:string, label:string, grade:number, gradeLabel:string, onDuty:boolean}
local function readJob(src)
    local player = Bridge.GetPlayer(src)
    if not player then
        return { name = 'unemployed', label = 'Unemployed', grade = 0, gradeLabel = '', onDuty = false }
    end

    if Bridge.framework == 'esx' then
        local job = player.job or {}
        return {
            name = job.name or 'unemployed',
            label = job.label or job.name or 'Unemployed',
            grade = tonumber(job.grade) or 0,
            gradeLabel = job.grade_label or '',
            onDuty = true, -- ESX has no standard on-duty field
            isBoss = job.grade_name == 'boss',
        }
    end

    local job = (player.PlayerData and player.PlayerData.job) or {}
    local grade = job.grade
    return {
        name = job.name or 'unemployed',
        label = job.label or job.name or 'Unemployed',
        grade = tonumber(type(grade) == 'table' and grade.level or grade) or 0,
        gradeLabel = (type(grade) == 'table' and grade.name) or '',
        onDuty = job.onduty ~= false,
        isBoss = job.isboss == true,
    }
end

function Bridge.GetJob(src)
    local memo = jobScope[coroutine.running()]
    if not memo or src == nil then return readJob(src) end
    local job = memo[src]
    if not job then
        job = readJob(src)
        memo[src] = job
    end
    return job
end

--- The game's own admin permission (qb: HasPermission levels, esx: group).
--- @param levels string[]
--- @return boolean
function Bridge.HasPermission(src, levels)
    local ok, res = pcall(function() return await().HasPermission(src, levels) end)
    return ok and res == true
end

--- A job's grade list, sorted by grade.
--- @return {grade:number, label:string}[]
function Bridge.GetJobGrades(jobName)
    local list = {}
    local ok, grades = pcall(function()
        if Bridge.framework == 'esx' then
            local ESX = exports['es_extended']:getSharedObject()
            local jobs = ESX.GetJobs and ESX.GetJobs() or {}
            return jobs[jobName] and jobs[jobName].grades
        end
        local QB = exports['qb-core']:GetCoreObject()
        return QB.Shared.Jobs[jobName] and QB.Shared.Jobs[jobName].grades
    end)
    if not ok or type(grades) ~= 'table' then return list end

    for key, g in pairs(grades) do
        local level = tonumber(type(g) == 'table' and g.grade or nil) or tonumber(key)
        if level then
            list[#list + 1] = { grade = level, label = (type(g) == 'table' and (g.label or g.name)) or tostring(level) }
        end
    end
    table.sort(list, function(a, b) return a.grade < b.grade end)
    return list
end

-- Money -----------------------------------------------------------------------
-- aty_lib maps 'cash'/'bank' to each framework's account names.

function Bridge.GetMoney(src, account)
    return tonumber(await().GetMoney(src, account)) or 0
end

function Bridge.GetBalances(src)
    return { cash = Bridge.GetMoney(src, 'cash'), bank = Bridge.GetMoney(src, 'bank') }
end

function Bridge.HasMoney(src, amount, account)
    return Bridge.GetMoney(src, account) >= amount
end

function Bridge.RemoveMoney(src, amount, account)
    if amount <= 0 then return true end
    if not Bridge.HasMoney(src, amount, account) then return false end
    await().RemoveMoney(src, amount, account)
    return true
end

function Bridge.AddMoney(src, amount, account)
    if amount <= 0 then return true end
    await().AddMoney(src, amount, account)
    return true
end

-- Inventory --------------------------------------------------------------------
-- aty_lib wraps 8 inventory systems (ox, qb, qs, ps, codem, tgiann, origen, gfx)
-- under one signature; metadata is passed through unchanged.

--- @param src number
--- @param item string
--- @param count number
--- @param metadata table|nil extra info shown in the inventory
function Bridge.AddItem(src, item, count, metadata)
    return await().AddItem(src, item, count or 1, metadata)
end

--- Removes `count` of an item; with `slot`, only that exact slot (one document).
--- @return boolean removed
function Bridge.RemoveItem(src, item, count, metadata, slot)
    local ok, res = pcall(function() return await().RemoveItem(src, item, count or 1, metadata, slot) end)
    return ok and res ~= false and res ~= nil
end

--- @return boolean
function Bridge.HasItem(src, item, count)
    local ok, res = pcall(function() return await().HasItem(src, item, count or 1) end)
    return ok and res == true
end

--- Every slot with its item name, slot number and metadata/info.
--- @return table
function Bridge.GetInventory(src)
    local ok, res = pcall(function() return await().GetInventory(src) end)
    return ok and type(res) == 'table' and res or {}
end

--- Registers a usable item (ESX RegisterUsableItem / QB CreateUseableItem).
--- @param item string
--- @param handler fun(src: number, itemData: table|nil)
function Bridge.RegisterItem(item, handler)
    CreateThread(function()
        await().RegisterItem(item, handler)
    end)
end

--- Inventories name metadata differently: qb `info`, ox `metadata`.
--- @return table|nil
function Bridge.ItemMeta(itemData)
    if type(itemData) ~= 'table' then return nil end
    return itemData.info or itemData.metadata or itemData
end

-- Society accounts --------------------------------------------------------------
-- Not covered by aty_lib; installed money scripts are tried in order.

local function accountName(society)
    local entry = Config.Societies[society]
    return (entry and entry.account) or society
end

--- @return boolean whether it was handled
function Bridge.AddSocietyMoney(society, amount)
    if not society or amount <= 0 then return false end
    local account = accountName(society)

    if GetResourceState('qb-banking') == 'started' then
        local ok, added = pcall(function()
            local bank = exports['qb-banking']
            -- qb-banking only creates a job account once someone in that job opens the
            -- bank; until then AddMoney returns false and the payment would be lost.
            if not bank:GetAccount(account) then bank:CreateJobAccount(account, 0) end
            return bank:AddMoney(account, amount, 'aty_billing')
        end)
        if ok and added then return true end
    end

    if GetResourceState('qb-management') == 'started' then
        local ok = pcall(function()
            exports['qb-management']:AddMoney(account, amount)
        end)
        if ok then return true end
    end

    if GetResourceState('esx_addonaccount') == 'started' then
        local handled = false
        TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. account, function(acc)
            if acc then
                acc.addMoney(amount)
                handled = true
            end
        end)
        if handled then return true end
    end

    return false
end

--- @return number|nil balance; nil if no script answers
function Bridge.GetSocietyMoney(society)
    local account = accountName(society)

    if GetResourceState('qb-banking') == 'started' then
        local ok, balance = pcall(function()
            return exports['qb-banking']:GetAccountBalance(account)
        end)
        if ok and balance then return tonumber(balance) end
    end

    if GetResourceState('qb-management') == 'started' then
        local ok, balance = pcall(function()
            return exports['qb-management']:GetAccount(account)
        end)
        if ok and balance then return tonumber(balance) end
    end

    if GetResourceState('esx_addonaccount') == 'started' then
        local balance
        TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. account, function(acc)
            if acc then balance = acc.money end
        end)
        if balance then return tonumber(balance) end
    end

    return nil
end

-- Messages to the UI --------------------------------------------------------------
-- Contract: payload is sent flat, not wrapped under `data`.

--- @param src number
--- @param action string
--- @param payload table|nil
function Bridge.Send(src, action, payload)
    TriggerClientEvent('aty_billing:message', src, action, payload or {})
end

--- Toast. `kind`: success | error | warn | accent | info
function Bridge.Notify(src, kind, title, desc)
    Bridge.Send(src, 'notify', { type = kind, title = title, desc = desc or '' })
end

--- Localized toast.
function Bridge.NotifyKey(src, kind, key, ...)
    local title, desc = Bridge.L2(key, ...)
    Bridge.Notify(src, kind, title, desc)
end

-- Database -----------------------------------------------------------------
-- aty_lib picks the driver and binds parameters, so every query in this
-- resource is parameterized by design.

function Bridge.Query(sql, params)
    return await().ExecuteSql(sql, params or {})
end

function Bridge.QueryAsync(sql, params)
    return await().ExecuteSqlAsync(sql, params or {})
end

--[[
    Callback bridge — our own event pair.

    aty_lib's client TriggerCallback silently died in production: the request
    never reached the server, no error was thrown, our own 5s timeout did not
    fire either, and neither "Unauthorized" nor "Error in callback" appeared on
    the server. Instead of depending on the function-reference layer behind the
    export, we use two plain events:

        client  aty_billing:cb  (name, reqId, payload)  →  server
        server  aty_billing:cbr (reqId, result)         →  client

    aty_lib is still used for money/player/SQL; the problem was only the
    client→server callback path.
]]

local callbacks = {}

--- Register a server callback. Safe to call during load: it writes to our own
--- table and does not wait for aty_lib.
function Bridge.RegisterCallback(name, fn)
    callbacks['aty_billing:' .. name] = fn
end

RegisterNetEvent('aty_billing:cb', function(name, reqId, payload)
    local src = source
    local fn = callbacks[name]

    if not fn then
        print(('^1[aty_billing] bilinmeyen callback: %s^0'):format(tostring(name)))
        TriggerClientEvent('aty_billing:cbr', src, reqId, nil)
        return
    end

    -- Handlers make yielding calls such as Bridge.Query, so they must run in
    -- their own coroutine.
    CreateThread(function()
        local co = coroutine.running()
        jobScope[co] = {}
        local ok, result = pcall(fn, src, payload)
        jobScope[co] = nil
        if not ok then
            print(('^1[aty_billing] callback %s hata verdi: %s^0'):format(name, result))
            result = nil
        end
        TriggerClientEvent('aty_billing:cbr', src, reqId, result)
    end)
end)
