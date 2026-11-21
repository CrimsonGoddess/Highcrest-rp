-- =========================================================================
-- SAFE ASSET LOADERS (Timeout-based to prevent infinite client hangs)
-- =========================================================================

AtyRestaurantUtils = {}

-- Unified time source for cook/fill timers. Both client and server MUST use the
-- same base or the 3D countdown breaks: the client reads GetCloudTimeAsInt() (Rockstar
-- cloud UTC), while a server using os.time() with a drifted/unsynced system clock would
-- make elapsed huge and pin the counter to 0. GetCloudTimeAsInt is immune to local clock
-- skew; os.time() is only a fallback if the native is unavailable.
function ATY_Now()
    local ok, t = pcall(function()
        if GetCloudTimeAsInt then return GetCloudTimeAsInt() end
        return nil
    end)
    if ok and type(t) == "number" and t > 100000 then
        return t
    end
    return os.time()
end

function AtyRestaurantUtils.SafeLoadModel(hash)
    if not IsModelValid(hash) then return false end
    if HasModelLoaded(hash) then return true end
    
    RequestModel(hash)
    local timeout = GetGameTimer()
    while not HasModelLoaded(hash) and GetGameTimer() - timeout < 5000 do
        Wait(10)
    end
    
    if not HasModelLoaded(hash) then
        print("^1[ATY_RESTAURANT ERROR]^7 Failed to load model: " .. tostring(hash))
        return false
    end
    return true
end

function AtyRestaurantUtils.SafeLoadAnimDict(dict)
    if not DoesAnimDictExist(dict) then return false end
    if HasAnimDictLoaded(dict) then return true end
    
    RequestAnimDict(dict)
    local timeout = GetGameTimer()
    while not HasAnimDictLoaded(dict) and GetGameTimer() - timeout < 5000 do
        Wait(10)
    end
    
    if not HasAnimDictLoaded(dict) then
        print("^1[ATY_RESTAURANT ERROR]^7 Failed to load anim dict: " .. tostring(dict))
        return false
    end
    return true
end

function AtyRestaurantUtils.SafeLoadPtfxAsset(asset)
    if HasNamedPtfxAssetLoaded(asset) or HasPtfxAssetLoaded(asset) then return true end
    
    RequestNamedPtfxAsset(asset)
    local timeout = GetGameTimer()
    while not HasNamedPtfxAssetLoaded(asset) and GetGameTimer() - timeout < 5000 do
        Wait(10)
    end
    
    if not HasNamedPtfxAssetLoaded(asset) then
        print("^1[ATY_RESTAURANT ERROR]^7 Failed to load ptfx asset: " .. tostring(asset))
        return false
    end
    return true
end

function AtyRestaurantUtils.SafeLoadAnimSet(set)
    if HasAnimSetLoaded(set) then return true end
    
    RequestAnimSet(set)
    local timeout = GetGameTimer()
    while not HasAnimSetLoaded(set) and GetGameTimer() - timeout < 5000 do
        Wait(10)
    end
    
    if not HasAnimSetLoaded(set) then
        print("^1[ATY_RESTAURANT ERROR]^7 Failed to load anim set: " .. tostring(set))
        return false
    end
    return true
end
