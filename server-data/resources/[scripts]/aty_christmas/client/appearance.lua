-- Snapshot of the character before turning into Santa, restored afterwards.
-- The snapshot is also kept in KVP so a resource restart / crash while being Santa
-- can still give the player their own character back on the next start.
-- Edit reloadClothingScript() to wire in another clothing / appearance script.
Xmas.Appearance = {}

local KVP = 'aty_christmas:snapshot'
local snapshot = nil

--- GET_PED_HEAD_BLEND_DATA writes a struct (every field padded to 8 bytes), so it
--- has to be read through a buffer; the plain Lua wrapper does not return the fields.
local function readHeadBlend(ped)
    local ok, res = pcall(function()
        local buf = string.rep('\0', 80)
        if not Citizen.InvokeNative(0x2746BD9D88C5C5D0, ped, buf, Citizen.ReturnResultAnyway()) then return nil end
        local function i(off) return (string.unpack('<i4', buf, off)) end
        local function f(off) return (string.unpack('<f', buf, off)) end
        return { i(1), i(9), i(17), i(25), i(33), i(41), f(49), f(57), f(65) }
    end)
    if not ok or type(res) ~= 'table' then return nil end
    -- freemode parents are 0..45; anything else means the read failed
    for n = 1, 6 do
        if res[n] < 0 or res[n] > 45 then return nil end
    end
    return res
end

function Xmas.Appearance.Capture(ped)
    local s = {
        model = GetEntityModel(ped),
        components = {}, props = {}, features = {}, overlays = {},
        hair = { GetPedHairColor(ped), GetPedHairHighlightColor(ped) },
        eye = GetPedEyeColor(ped),
    }
    for n = 0, 11 do
        s.components[n + 1] = { n, GetPedDrawableVariation(ped, n), GetPedTextureVariation(ped, n), GetPedPaletteVariation(ped, n) }
    end
    for n = 0, 7 do
        s.props[n + 1] = { n, GetPedPropIndex(ped, n), GetPedPropTextureIndex(ped, n) }
    end
    for n = 0, 19 do s.features[n + 1] = { n, GetPedFaceFeature(ped, n) } end
    for n = 0, 12 do
        local ok, value, colourType, first, second, opacity = GetPedHeadOverlayData(ped, n)
        if ok then s.overlays[#s.overlays + 1] = { n, value, colourType, first, second, opacity } end
    end
    s.blend = readHeadBlend(ped)
    snapshot = s
    SetResourceKvp(KVP, json.encode(s))
    return s
end

function Xmas.Appearance.HasSnapshot()
    return snapshot ~= nil
end

--- Snapshot left behind by a restart while the player was Santa.
function Xmas.Appearance.LoadPending()
    local raw = GetResourceKvpString(KVP)
    if not raw or raw == '' then return false end
    local ok, s = pcall(json.decode, raw)
    if ok and type(s) == 'table' and s.model then
        snapshot = s
        return true
    end
    DeleteResourceKvp(KVP)
    return false
end

function Xmas.Appearance.ApplySanta()
    local cfg = Config.Santa
    local hash = Xmas.LoadModel(cfg.Model)
    local useOutfit = false
    if not hash then
        hash = Xmas.LoadModel(cfg.FallbackModel)
        useOutfit = true
    end
    Xmas.Report('santa', ('model=%s inGame=%s fallback=%s current=%s'):format(
        cfg.Model, tostring(not useOutfit), tostring(useOutfit and cfg.FallbackModel or '-'), tostring(GetEntityModel(PlayerPedId()))))
    if not hash then return false end

    local hp, armour = GetEntityHealth(PlayerPedId()), GetPedArmour(PlayerPedId())
    SetPlayerModel(PlayerId(), hash)
    SetModelAsNoLongerNeeded(hash)
    local ped = PlayerPedId()
    SetPedDefaultComponentVariation(ped)
    if useOutfit then
        for _, c in ipairs(cfg.Outfit.components or {}) do
            SetPedComponentVariation(ped, c.id, c.drawable, c.texture or 0, 0)
        end
        for _, p in ipairs(cfg.Outfit.props or {}) do
            SetPedPropIndex(ped, p.id, p.drawable, p.texture or 0, true)
        end
    end
    if hp > 0 then SetEntityHealth(ped, hp) end
    SetPedArmour(ped, armour)
    if cfg.Invincible then SetEntityInvincible(ped, true) end
    return true
end

local function reloadClothingScript()
    if not Config.Santa.ReloadSkin then return end
    if GetResourceState('aty_clothing') == 'started' then
        pcall(function() exports['aty_clothing']:ResetPedAppearance() end)
    elseif GetResourceState('illenium-appearance') == 'started' then
        TriggerEvent('illenium-appearance:client:reloadSkin')
    elseif GetResourceState('qb-clothing') == 'started' then
        TriggerServerEvent('qb-clothes:loadPlayerSkin')
    end
end

local function applySnapshot(ped, s)
    if s.blend then
        local b = s.blend
        SetPedHeadBlendData(ped, b[1], b[2], b[3], b[4], b[5], b[6], b[7], b[8], b[9], false)
    end
    for _, f in ipairs(s.features or {}) do SetPedFaceFeature(ped, f[1], f[2]) end
    for _, o in ipairs(s.overlays or {}) do
        SetPedHeadOverlay(ped, o[1], o[2], o[6])
        if o[3] and o[3] > 0 then SetPedHeadOverlayColor(ped, o[1], o[3], o[4], o[5]) end
    end
    for _, c in ipairs(s.components or {}) do SetPedComponentVariation(ped, c[1], c[2], c[3], c[4]) end
    for _, p in ipairs(s.props or {}) do
        if p[2] == -1 then ClearPedProp(ped, p[1]) else SetPedPropIndex(ped, p[1], p[2], p[3], true) end
    end
    if s.hair then SetPedHairColor(ped, s.hair[1], s.hair[2]) end
    if s.eye then SetPedEyeColor(ped, s.eye) end
end

--- Gives the player their own character back. With `noYield` (resource stop) it
--- never waits: when the model is not loaded the KVP copy is kept for next start.
function Xmas.Appearance.Restore(noYield)
    local s = snapshot
    local ped = PlayerPedId()
    SetEntityInvincible(ped, false)
    if not s then
        reloadClothingScript()
        return
    end

    -- keep the health / armour the player has now, not what they had before
    local hp, armour = GetEntityHealth(ped), GetPedArmour(ped)
    if GetEntityModel(ped) ~= s.model then
        if noYield then
            if not HasModelLoaded(s.model) then
                reloadClothingScript()
                return -- snapshot stays in KVP, restored on next start
            end
        elseif not Xmas.LoadModel(s.model) then
            reloadClothingScript()
            return
        end
        SetPlayerModel(PlayerId(), s.model)
        SetModelAsNoLongerNeeded(s.model)
        ped = PlayerPedId()
    end

    applySnapshot(ped, s)
    if hp > 0 then SetEntityHealth(ped, math.min(hp, GetEntityMaxHealth(ped))) end
    SetPedArmour(ped, armour)

    snapshot = nil
    DeleteResourceKvp(KVP)
    reloadClothingScript()
end
