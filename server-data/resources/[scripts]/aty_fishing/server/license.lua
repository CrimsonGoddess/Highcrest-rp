-- Fishing licence integration.
--
-- The licence lives in three places and this file is the only thing that knows
-- how they fit together:
--
--   permit  -> qb-core PlayerData.metadata.licences[<MetadataKey>]
--              the actual authority; other resources can read/write it
--   record  -> aty_mdt mdt_user_licenses row
--              what police see, and what they can suspend
--   card    -> the fishing_license inventory item
--              the physical document the player has to carry
--
-- Everything else in the resource asks GetFishingLicenseState() and never
-- touches these three directly.

while not modules do
    Wait(100)
end

local function licenseCfg()
    return Config.FishingLicense or {}
end

local function mdtCfg()
    return licenseCfg().Mdt or {}
end

local function mdtAvailable()
    local m = mdtCfg()
    if not m.Enabled then return false end
    return GetResourceState(m.Resource or "aty_mdt") == "started"
end

--- Reads the framework permit flag.
--- Returns nil when the framework has no licence store, so callers can fall
--- back to the MDT record instead of assuming "no licence".
local function GetPermitFlag(source)
    if Utils.Framework ~= "qb-core" then return nil end

    local player = modules.GetPlayer(source)
    if not player or not player.PlayerData then return false end

    local licences = player.PlayerData.metadata and player.PlayerData.metadata.licences
    if not licences then return false end

    return licences[licenseCfg().MetadataKey or "fishing"] and true or false
end

local function SetPermitFlag(source, value)
    if Utils.Framework ~= "qb-core" then return false end

    local player = modules.GetPlayer(source)
    if not player or not player.PlayerData then return false end

    local licences = player.PlayerData.metadata.licences or {}
    licences[licenseCfg().MetadataKey or "fishing"] = value and true or false
    player.Functions.SetMetaData("licences", licences)

    return true
end

local function GetMdtLicenseRow(identifier)
    if not identifier or not mdtAvailable() then return nil end

    local m = mdtCfg()
    local rows = modules.ExecuteSql(
        ("SELECT id, status FROM %s WHERE identifier = ? AND type = ? LIMIT 1"):format(m.Table or "mdt_user_licenses"),
        { identifier, m.Type or "fishing_license" }
    )

    return rows and rows[1] or nil
end

--- The single source of truth for a player's licence.
--- @return table { permit = bool, card = bool, suspended = bool }
function GetFishingLicenseState(source)
    local cfg = licenseCfg()

    if not cfg.Enabled then
        return { permit = true, card = true, suspended = false }
    end

    local identifier = modules.GetIdentifier(source)
    local row = GetMdtLicenseRow(identifier)

    -- Either issuing path counts. Police hand the licence out from the MDT and
    -- never touch framework metadata, so an MDT row is a permit in its own
    -- right; on ESX it is the only record there is.
    local metaPermit = GetPermitFlag(source) == true
    local permit = metaPermit or row ~= nil

    -- Write back once so other resources reading metadata.licences agree with
    -- us. Self-limiting: after this the flag is set and the branch stops firing.
    if permit and not metaPermit then
        SetPermitFlag(source, true)
    end

    return {
        permit = permit,
        card = (not cfg.RequireCard) or modules.HasItem(source, cfg.Item or "fishing_license", 1),
        suspended = row ~= nil and row.status == "Suspended",
    }
end

--- Issues the permit and registers it with the MDT. The card itself is handed
--- over separately by whoever sells it.
function GrantFishingLicense(source)
    local cfg = licenseCfg()
    if not cfg.Enabled then return false end

    local identifier = modules.GetIdentifier(source)
    if not identifier then return false end

    SetPermitFlag(source, true)

    -- AddLicenseToPlayer is a plain INSERT, so guard against duplicate rows
    if mdtAvailable() and not GetMdtLicenseRow(identifier) then
        local m = mdtCfg()
        local ok, err = pcall(function()
            exports[m.Resource or "aty_mdt"]:AddLicenseToPlayer(source, {
                id = identifier,
                license = {
                    title = m.Title or "Fishing License",
                    type = m.Type or "fishing_license",
                }
            })
        end)

        if not ok then
            print(("^3[aty_fishing] Could not register the licence with the MDT: %s^7"):format(tostring(err)))
        end
    end

    return true
end

--- Files an MDT report so police have something to act on after the fact.
--- Called from the same place as the dispatch ping, so it inherits its chance
--- and per-player cooldown instead of spamming a report per catch.
function FileIllegalFishingReport(source, zoneData)
    local m = mdtCfg()
    if not m.ReportOnIllegal or not mdtAvailable() then return end

    local identifier = modules.GetIdentifier(source)
    if not identifier then return end

    local name = modules.GetPlayerNameBySource(source) or _L("dispatch_unknown_suspect")
    local coords = GetEntityCoords(GetPlayerPed(source))

    local ok, err = pcall(function()
        exports[m.Resource or "aty_mdt"]:addReport({
            title = _L("mdt_report_title"),
            description = _L("mdt_report_desc",
                zoneData.name or _L("dispatch_unknown_location"),
                ("%.1f, %.1f"):format(coords.x, coords.y)
            ),
            suspects = { { id = identifier, name = name } },
            risk = m.ReportRisk or "Low",
            riskColor = m.ReportRiskColor or "#FFC107",
            createdBy = m.ReportAuthor or "Harbour Patrol",
        })
    end)

    if not ok then
        print(("^3[aty_fishing] Could not file the MDT report: %s^7"):format(tostring(err)))
    end
end

--- Whether the player may fish in this zone.
--- @return boolean ok, string|nil reasonLocaleKey
function CheckFishingLicense(source, zoneData)
    local cfg = licenseCfg()
    if not cfg.Enabled then return true end
    if not zoneData.isPublicZone then return true end

    local state = GetFishingLicenseState(source)

    if not state.permit then return false, "need_fishing_license" end
    if not state.card then return false, "need_license_card" end

    -- A suspension bans selling, not fishing
    return true
end

--- Whether the player may sell at the fish market.
--- @return boolean ok, string|nil reasonLocaleKey
function CheckFishingSalePermission(source)
    local cfg = licenseCfg()
    if not cfg.Enabled then return true end
    if not mdtCfg().BlockSellWhenSuspended then return true end

    if GetFishingLicenseState(source).suspended then
        return false, "license_suspended_sell"
    end

    return true
end

-- Lets other resources (cityhall, an admin menu, a police script) hand out the
-- licence without reimplementing the three-way write.
exports("GrantFishingLicense", GrantFishingLicense)
exports("GetFishingLicenseState", GetFishingLicenseState)

-- Startup self-check. Without it a missing MDT table just makes every licence
-- silently fall back to metadata-only, which is very hard to notice.
CreateThread(function()
    local cfg = licenseCfg()
    if not cfg.Enabled or not mdtCfg().Enabled then return end

    local waited = 0
    while not Utils.SQLScript and waited < 60000 do
        Wait(500)
        waited = waited + 500
    end
    if not Utils.SQLScript then return end

    local m = mdtCfg()
    local res = m.Resource or "aty_mdt"

    if GetResourceState(res) ~= "started" then
        print(("^3[aty_fishing] %s is not running — licences will work but won't appear in the MDT.^7"):format(res))
        return
    end

    local tbl = m.Table or "mdt_user_licenses"
    local exists = modules.ExecuteSql(("SHOW TABLES LIKE '%s'"):format(tbl), {})

    if not exists or #exists == 0 then
        print(("^1[aty_fishing] MDT table '%s' not found. Import %s/data/qb.sql or disable Config.FishingLicense.Mdt.^7"):format(tbl, res))
    end
end)
