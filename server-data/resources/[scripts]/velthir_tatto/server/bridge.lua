-- Framework bridge (server). All other server code only uses Bridge.*.
-- Framework, money and permissions go through aty_lib (Modules / Utils); what aty_lib has no equivalent for
-- (society accounts, esx accounts other than cash / bank) stays here.
Bridge = {}

local Modules, Utils
-- 'down': aty_lib modules unavailable. Does NOT fall back to standalone (that skips payment); identity / money / permissions stay off.
local FW = 'standalone'
local ready = false

local function started(name) return GetResourceState(name) == 'started' end

-- waits for aty_lib (call from an event / callback / thread)
local function mods()
    while not ready do Wait(50) end
    return Modules
end

local FRAMEWORK_RES = { 'qbx_core', 'qb-core', 'es_extended' }

local function detect()
    -- aty_lib reports qbx as qb-core; told apart here
    if Utils.Framework == 'qb-core' then
        return started('qbx_core') and 'qbx' or 'qb'
    elseif Utils.Framework == 'es_extended' then
        return 'esx'
    elseif started('qbx_core') then
        return 'qbx'
    end
    return 'standalone'
end

CreateThread(function()
    while not started('aty_lib') do Wait(100) end
    local ok, m, u = pcall(function()
        return exports['aty_lib']:getModules(), exports['aty_lib']:getUtils()
    end)
    if not (ok and m and u) then
        FW = 'down'
        ready = true
        print('^1[velthir_tatto]^7 aty_lib modules unavailable; identity / money / permissions are off (check the aty_lib log)')
        return
    end
    Modules, Utils = m, u
    local detected = detect()
    -- framework still starting (aty_lib may have stopped looking): wait up to 15 s
    for _ = 1, 150 do
        if detected ~= 'standalone' or Config.Framework == 'standalone' then break end
        local pending = false
        for _, r in ipairs(FRAMEWORK_RES) do
            local s = GetResourceState(r)
            if s == 'starting' or s == 'stopped' then pending = true end
        end
        if not pending then break end
        Wait(100)
        Utils = exports['aty_lib']:getUtils() or Utils
        detected = detect()
    end
    local want = Config.Framework
    if want == 'auto' or want == detected then
        FW = detected
    else
        print(('^3[velthir_tatto]^7 Config.Framework = %s but detected = %s; running standalone (no payments)'):format(tostring(want), detected))
    end
    ready = true
    print(('^2[velthir_tatto]^7 aty_lib | framework: %s'):format(FW))
end)

---------------------------------------------------------------------------
-- DATABASE (aty_lib picks oxmysql / ghmattimysql / mysql-async)
---------------------------------------------------------------------------
-- Awaited. SELECT -> rows, INSERT/UPDATE -> { insertId, affectedRows }, nil = failed
function Bridge.Sql(query, params)
    local m = mods()
    if not m then return nil end
    return m.ExecuteSql(query, params or {})
end

-- Fire-and-forget (never yields; safe while the resource stops)
function Bridge.SqlAsync(query, params)
    if Modules then return Modules.ExecuteSqlAsync(query, params or {}) end
end

function Bridge.Framework()
    mods()
    return FW
end

-- { key, name, job, grade, duty } or nil (character not loaded)
-- Identity lookups cost ~0.2 ms (three aty_lib exports), so results are cached for a few seconds and dropped
-- right away on job / duty changes, logout and disconnect. Callers must not modify the returned table.
local identCache = {}       -- [src] = { ident, expires }
local IDENT_TTL = 60000      -- job / duty / logout events drop the entry earlier

function Bridge.Forget(src)
    identCache[tonumber(src) or -1] = nil
end

local function readIdentity(src)
    local m = mods()
    if FW == 'down' then return nil end
    if FW == 'standalone' then
        local lic = m.GetPlayerLicense(src, 'license')
        if not lic then return nil end
        return { key = lic, name = GetPlayerName(src), job = nil, grade = 0, duty = true }
    end
    -- key format (cid:<citizenid> / esx:<identifier>) is stored in the DB; do not change it
    local id = m.GetIdentifier(src)
    if not id then return nil end
    local job = m.GetPlayerJob(src) or {}
    local okName, name = pcall(m.GetPlayerNameBySource, src)
    if not okName or type(name) ~= 'string' then name = GetPlayerName(src) or '' end
    return {
        key = (FW == 'esx' and 'esx:' or 'cid:') .. id,
        name = name:gsub('^%s+', ''),
        job = job.name,
        grade = tonumber(job.grade) or 0,
        duty = job.onDuty ~= false, -- esx without duty support gives nil: counts as on duty
    }
end

function Bridge.Identity(src)
    src = tonumber(src)
    if not src or src <= 0 then return nil end
    local now = GetGameTimer()
    local c = identCache[src]
    if c and c[2] > now then return c[1] end
    local ident = readIdentity(src)
    if ident then identCache[src] = { ident, now + IDENT_TTL } else identCache[src] = nil end
    return ident
end

-- framework events that change identity (qb / qbx / esx); unknown events simply never fire
for _, ev in ipairs({ 'QBCore:Server:OnJobUpdate', 'QBCore:Server:SetDuty', 'QBCore:Server:OnPlayerUnload',
                      'QBCore:Server:PlayerLoaded', 'esx:setJob', 'esx:playerLogout', 'esx:playerLoaded' }) do
    AddEventHandler(ev, function(src)
        if type(src) == 'table' then src = src.PlayerData and src.PlayerData.source or src.source end
        src = tonumber(src)
        if not src then return end
        Bridge.Forget(src)
        TriggerClientEvent('velthir_tatto:c:staff', src)     -- the client re-checks its artist status
    end)
end
AddEventHandler('playerDropped', function() identCache[source] = nil end)

---------------------------------------------------------------------------
-- MONEY
---------------------------------------------------------------------------
local function loaded(src) return mods().GetIdentifier(src) ~= nil end

-- aty_lib knows only cash / bank on esx; other esx accounts (black_money etc.) are read from the player object.
local function esxOther(src, acc)
    if FW ~= 'esx' or acc == 'cash' or acc == 'bank' then return nil end
    return mods().GetPlayer(src)
end

function Bridge.GetMoney(src, acc)
    local fw = Bridge.Framework()
    if fw == 'standalone' or fw == 'down' or not loaded(src) then return 0 end
    local x = esxOther(src, acc)
    if x then
        local a = x.getAccount(acc)
        return a and a.money or 0
    end
    return tonumber(Modules.GetMoney(src, acc)) or 0
end

-- aty_lib Add/RemoveMoney takes no reason, so the framework money log shows none
function Bridge.RemoveMoney(src, acc, amount, reason)
    if amount <= 0 then return true end
    local fw = Bridge.Framework()
    if fw == 'standalone' then return true end -- standalone: no economy
    if fw == 'down' or not loaded(src) then return false end
    local x = esxOther(src, acc)
    if x then
        local a = x.getAccount(acc)
        if not a or a.money < amount then return false end
        x.removeAccountMoney(acc, amount, reason)
        return true
    end
    return Modules.RemoveMoney(src, amount, acc) == true
end

function Bridge.AddMoney(src, acc, amount, reason)
    if amount <= 0 then return true end
    local fw = Bridge.Framework()
    if fw == 'standalone' then return true end
    if fw == 'down' or not loaded(src) then return false end
    local x = esxOther(src, acc)
    if x then
        x.addAccountMoney(acc, amount, reason)
        return true
    end
    Modules.AddMoney(src, amount, acc)
    return true
end

-- Tries the accounts in order and charges the first with enough money. Returns the account name.
function Bridge.Charge(src, amount, reason)
    if amount <= 0 then return 'free' end
    local fw = Bridge.Framework()
    if fw == 'standalone' then return 'free' end
    if fw == 'down' then return nil end
    for _, acc in ipairs(Config.PayAccounts) do
        if Bridge.GetMoney(src, acc) >= amount then
            if Bridge.RemoveMoney(src, acc, amount, reason) then return acc end
        end
    end
    return nil
end

function Bridge.Refund(src, acc, amount, reason)
    if acc == 'free' or amount <= 0 then return end
    Bridge.AddMoney(src, acc, amount, reason)
end

---------------------------------------------------------------------------
-- SOCIETY ACCOUNT
-- Kept local: aty_lib's society functions have no Renewed-Banking, a fixed esx prefix and no handler choice.
---------------------------------------------------------------------------
function Bridge.AddSociety(job, amount)
    if not Config.Society.Enabled or amount <= 0 or not job then return false end
    if Config.Society.Custom then
        local ok, res = pcall(Config.Society.Custom, job, amount)
        return ok and res ~= false
    end
    local h = Config.Society.Handler
    local function try(name, fn)
        if (h == 'auto' or h == name) and started(name) then
            local ok, res = pcall(fn)
            if ok and res ~= false then return true end
        end
        return false
    end
    if try('Renewed-Banking', function() return exports['Renewed-Banking']:addAccountMoney(job, amount) end) then return true end
    if try('qb-banking', function() return exports['qb-banking']:AddMoney(job, amount, 'tattoo') end) then return true end
    if try('qb-management', function() return exports['qb-management']:AddMoney(job, amount) end) then return true end
    if (h == 'auto' or h == 'esx_addonaccount') and started('esx_addonaccount') then
        local done = false
        TriggerEvent('esx_addonaccount:getSharedAccount', Config.Society.EsxPrefix .. job, function(account)
            if account then account.addMoney(amount); done = true end
        end)
        return done
    end
    return false
end

-- esx shared account (synchronous: esx_addonaccount answers immediately)
local function esxShared(job)
    if not started('esx_addonaccount') then return nil end
    local acc
    TriggerEvent('esx_addonaccount:getSharedAccount', Config.Society.EsxPrefix .. job, function(a) acc = a end)
    return acc
end

-- Society system: the first banking resource that answers is used for balance and withdrawals
local function societyHandlers(job)
    local h = Config.Society.Handler
    local list = {
        { 'Renewed-Banking',
          function() return exports['Renewed-Banking']:getAccountMoney(job) end,
          function(a) return exports['Renewed-Banking']:removeAccountMoney(job, a) end },
        { 'qb-banking',
          function() return exports['qb-banking']:GetAccountBalance(job) end,
          function(a) return exports['qb-banking']:RemoveMoney(job, a, 'tattoo-boss') end },
        { 'qb-management',
          function() return exports['qb-management']:GetAccount(job) end,
          function(a) return exports['qb-management']:RemoveMoney(job, a) end },
        { 'esx_addonaccount',
          function() local acc = esxShared(job); return acc and acc.money end,
          function(a)
              local acc = esxShared(job)
              if not acc or (tonumber(acc.money) or 0) < a then return false end
              acc.removeMoney(a)
              return true
          end },
    }
    local out = {}
    for _, e in ipairs(list) do
        if (h == 'auto' or h == e[1]) and started(e[1]) then out[#out + 1] = e end
    end
    return out
end

local function societyPick(job)
    for _, e in ipairs(societyHandlers(job)) do
        local ok, res = pcall(e[2])
        if ok and tonumber(res) then return e, tonumber(res) end
    end
end

-- Society balance; nil if unknown
function Bridge.SocietyBalance(job)
    if not job then return nil end
    if Config.Society.Balance then
        local ok, res = pcall(Config.Society.Balance, job)
        return ok and tonumber(res) or nil
    end
    local _, bal = societyPick(job)
    return bal
end

-- Takes money from the society (false if not enough)
function Bridge.SocietyRemove(job, amount)
    if not job or amount <= 0 then return false end
    if Config.Society.Remove then
        local ok, res = pcall(Config.Society.Remove, job, amount)
        return ok and res ~= false
    end
    local e, bal = societyPick(job)
    if not e or not bal or bal < amount then return false end
    local ok, res = pcall(e[3], amount)
    return ok and res ~= false
end

function Bridge.GradeOf(ident)
    return VT.Grade(ident and ident.grade or 0)
end

---------------------------------------------------------------------------
-- OTHER
---------------------------------------------------------------------------
function Bridge.Notify(src, msg, kind)
    TriggerClientEvent('velthir_tatto:notify', src, msg, kind or 'inform')
end

-- Framework admin: qb 'admin' / 'god', esx 'admin' / 'superadmin'. qbx: ACE only.
local ADMIN_LEVELS = { qb = { 'admin', 'god' }, esx = { 'admin', 'superadmin' } }

function Bridge.IsAdmin(src)
    if src == 0 then return true end
    if IsPlayerAceAllowed(src, Config.AdminAce) then return true end
    local levels = ADMIN_LEVELS[Bridge.Framework()]
    if not levels then return false end
    return Modules.HasPermission(src, levels) == true
end

-- Usable item (aty_lib RegisterItem: qb / esx). Standalone + ox_inventory: add
-- server = { export = 'velthir_tatto.useTablet' } to the item definition.
function Bridge.RegisterUsable(item, cb)
    CreateThread(function()
        local m = mods()
        if FW == 'down' then return end
        m.RegisterItem(item, function(src) cb(src) end)
    end)
end

function Bridge.IsArtist(ident)
    if not ident or not ident.job then return false end
    local min = Config.Job.Names[ident.job]
    if min == nil then return false end
    return (ident.grade or 0) >= min
end

-- Number of on-duty artists on the server
function Bridge.ArtistsOnDuty()
    local n = 0
    for _, id in ipairs(GetPlayers()) do
        local ident = Bridge.Identity(tonumber(id))
        if Bridge.IsArtist(ident) and (ident.duty or not Config.Job.RequireDuty) then n = n + 1 end
    end
    return n
end
