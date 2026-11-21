-- [client/open.lua]

local UI_OPEN = false
local TempBuilderProps = {}

-- Safe wrapper: calls AtyLib.TriggerCallback only if AtyLib is ready.
-- Returns fallback value if AtyLib is nil (resource still loading).
local function SafeCallback(name, data, fallback)
    if not AtyLib or not AtyLib.TriggerCallback then
        print("^3[ATY_RESTAURANT] WARNING: AtyLib not ready for callback '" .. tostring(name) .. "'. Is aty_lib started?^7")
        return fallback
    end
    return AtyLib.TriggerCallback(name, data)
end


-- Exposed NUI Toggles
function ToggleManagementUI(state, data, isFromAdmin)
    if UI_OPEN == state then return end
    UI_OPEN = state
    SetNuiFocus(state, state)
    
    if state then
        SendNUIMessage({
            action = "setLocales",
            locales = Locales
        })
        if not isFromAdmin then
            SendNUIMessage({
                action = "openManagement",
                restaurantData = data or { cash = 0, hygiene = 100, reputation = 50 }
            })
        end
    else
        CancelBuilder()
        for k, v in pairs(TempBuilderProps) do
            if DoesEntityExist(v) then DeleteEntity(v) end
        end
        TempBuilderProps = {}
        
        SendNUIMessage({
            action = "closeUI"
        })
    end
end

RegisterNUICallback("closeMenu", function(data, cb)
    UI_OPEN = false
    SetNuiFocus(false, false)
    CancelBuilder()
    for k, v in pairs(TempBuilderProps) do
        if DoesEntityExist(v) then DeleteEntity(v) end
    end
    TempBuilderProps = {}
    
    isPosOpen = false
        if posProp and DoesEntityExist(posProp) then
            DetachEntity(posProp, true, true)
            SetEntityAsMissionEntity(posProp, true, true)
            DeleteEntity(posProp)
            posProp = nil
        end
        
        local notepadHash = GetHashKey("aty_notepad")
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        local obj = GetClosestObjectOfType(pos.x, pos.y, pos.z, 3.0, notepadHash, false, false, false)
        while obj ~= 0 and obj ~= nil do
            DetachEntity(obj, true, true)
            SetEntityAsMissionEntity(obj, true, true)
            DeleteEntity(obj)
            obj = GetClosestObjectOfType(pos.x, pos.y, pos.z, 3.0, notepadHash, false, false, false)
        end
    ClearPedTasks(PlayerPedId())
    ClearPedSecondaryTask(PlayerPedId())
    isOpeningPos = false
    
    cb("ok")
end)

RegisterNUICallback("notify", function(data, cb)
    if SharedLib and SharedLib.Notify then
        local msg = data.title and (data.title .. " - " .. data.message) or data.message
        SharedLib.Notify(msg, data.type)
    end
    cb(1)
end)

-- Example Export to trigger from outside
exports('OpenManagement', function(restaurantData)
    ToggleManagementUI(true, restaurantData)
end)

RegisterNetEvent("aty_restaurant:client:OpenManagementUI", function(restId)
    local restData = ATY_Restaurants_Cache and (ATY_Restaurants_Cache[restId] or ATY_Restaurants_Cache[tostring(restId)]) or nil
    if restData then
        ToggleManagementUI(true, { cash = restData.cash, hygiene = restData.hygiene, reputation = restData.reputation, id = restId, state = restData.state, owner_citizenid = restData.owner_citizenid, stations = restData.stations })
    else
        ToggleManagementUI(true)
    end
end)

--- Open the phone. `app` is optional: "food" or "courier" opens straight into that app,
--- anything else lands on the home screen. Wire this to your own phone item or key.
RegisterNetEvent("aty_restaurant:client:OpenDeliveryApp", function(app)
    -- With gfx-phone the apps are on that phone (client/gfxphone.lua).
    if ATY_OpenPhoneApp and ATY_OpenPhoneApp(app == "courier" and "courier" or "food") then return end
    if UI_OPEN then return end
    UI_OPEN = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "setLocales",
        locales = Locales
    })
    SendNUIMessage({
        action = "openPhone",
        app = (app == "food" or app == "courier") and app or nil
    })
end)

RegisterCommand("foodapp", function()
    TriggerEvent("aty_restaurant:client:OpenDeliveryApp")
end, false)

RegisterNUICallback("getAdminRestaurants", function(data, cb)
    cb({ restaurants = ATY_Restaurants_Cache or {} })
end)
RegisterNUICallback("getFreezerItems", function(data, cb)
    local restId = tonumber(data.restId)
    local stationId = tonumber(data.stationId)
    
    local freezers = GlobalState.ATY_Freezers or {}
    local restData = freezers[restId] or freezers[tostring(restId)]
    if restData then
        local stationData = restData[stationId] or restData[tostring(stationId)]
        if stationData then
            cb(stationData)
            return
        end
    end
    cb({})
end)

RegisterNUICallback("getPrepBoardItems", function(data, cb)
    local restId = tonumber(data.restId)
    local stationId = tonumber(data.stationId)
    
    local stock = GlobalState.ATY_PrepStock or {}
    local key = tostring(restId) .. "_" .. tostring(stationId)
    if stock[key] then
        cb(stock[key])
        return
    end
    cb({})
end)

RegisterNUICallback("getPrepBoardStock", function(data, cb)
    local restId = tonumber(data.restId)
    local stationId = tonumber(data.stationId)
    
    local stock = GlobalState.ATY_PrepStock or {}
    local key = tostring(restId) .. "_" .. tostring(stationId)
    local dict = {}
    
    if stock[key] then
        for _, item in ipairs(stock[key]) do
            if item.id then
                dict[item.id] = (dict[item.id] or 0) + item.count
            end
        end
    end
    
    cb(dict)
end)

RegisterNUICallback("getPlayerPrepBoardItems", function(data, cb)
    local counts = SafeCallback("GetPlayerPrepBoardItemCounts", data.restId)
    cb(counts or {})
end)

-- Returns how many of each allowed item the player has in their inventory
RegisterNUICallback("getPlayerFreezerItems", function(data, cb)
    local counts = SafeCallback("GetPlayerFreezerItemCounts", nil)
    cb(counts or {})
end)

RegisterNUICallback("getIngredientPool", function(data, cb)
    local pool = {}
    for _, item in ipairs(Config.Items) do
        table.insert(pool, {
            id = item.name,
            name = Config.GetItemLabel and Config.GetItemLabel(item.name) or item.name,
            cost = item.cost or 0,
            icon = item.icon or 'ph ph-package',
            image = item.image,
            category = item.category
        })
    end
    cb(pool)
end)

RegisterNUICallback("getPrepRecipes", function(data, cb)
    local restId = data.restId
    if not restId then return cb({}) end
    local numRestId = tonumber(restId)
    local rest = ATY_Restaurants_Cache[numRestId] or ATY_Restaurants_Cache[tostring(restId)]
    if not rest or not rest.data or not rest.data.menus then return cb({}) end
    
    local recipes = {}
    for _, recipe in ipairs(rest.data.menus) do
        local copy = json.decode(json.encode(recipe))
        for catKey, catRecipes in pairs(Config.RecipePresets) do
            for _, cfgRecipe in ipairs(catRecipes.recipes) do
                if cfgRecipe.label == copy.label then
                    copy.fryerModifier = cfgRecipe.fryerModifier
                    break
                end
            end
        end

        local st = copy.station and string.lower(copy.station) or ""
        -- Prep Board acts as the main assembly point for all food (Prep, Grill, Fryer)
        if st ~= "drinks" and st ~= "microwave" then
            table.insert(recipes, copy)
        end
    end
    cb(recipes)
end)

RegisterNUICallback("getRecipeOutputItems", function(data, cb)
    cb(Config.RecipeOutputItems or {})
end)

RegisterNUICallback("getMenuCategories", function(data, cb)
    cb(Config.MenuCategories or {})
end)

RegisterNUICallback("storeToFreezer", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:PutItemToFreezer", data.restId, data.stationId, data.itemName, data.count)
    cb(1)
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if posProp and DoesEntityExist(posProp) then
            DetachEntity(posProp, true, true)
            SetEntityAsMissionEntity(posProp, true, true)
            DeleteEntity(posProp)
        end
        for k, v in pairs(TempBuilderProps) do
            if DoesEntityExist(v) then DeleteEntity(v) end
        end
    end
end)

RegisterNUICallback("takeFromFreezer", function(data, cb)
    TriggerServerEvent('aty_restaurant:server:TakeItemFromFreezer', data.restId, data.stationId, data.itemName, data.count)
    cb(1)
end)

RegisterNUICallback("storeToPrepBoard", function(data, cb)
    TriggerServerEvent('aty_restaurant:server:DepositToPrepBoardInv', data.restId, data.stationId, data.itemName, data.count)
    cb(1)
end)

RegisterNUICallback("takeFromPrepBoard", function(data, cb)
    -- `stage` was dropped here, so the server fell back to "any stage" and could hand back
    -- a different cook stage than the one the player clicked. It already accepts it.
    TriggerServerEvent('aty_restaurant:server:TakeFromPrepBoard', data.restId, data.stationId, data.itemName, data.count, data.stage)
    cb(1)
end)

RegisterNUICallback("cleanPrepBoard", function(data, cb)
    if lib.progressBar({ duration = 3000, label = _t('progress_cleaning'), useWhileDead = false, canCancel = true, disable = { move = true }, anim = { dict = "amb@world_human_maid_clean@", clip = "base" } }) then
        TriggerServerEvent('aty_restaurant:server:CleanPrepBoard', data.restId, data.stationId)
    end
    cb(1)
end)

RegisterNUICallback("takeToHand", function(data, cb)
    if exports.aty_restaurant:IsHoldingFood() then
        TriggerEvent('aty_restaurant:client:ShowNotification', 'error', 'Error', _t('ui_main_you_are_already_holding_something'))
        cb(0)
        return
    end
    TriggerServerEvent('aty_restaurant:server:TakeItemToHand', data.restId, data.stationId, data.itemName, data.propType, data.stage)
    cb(1)
end)

RegisterNUICallback("craftPrepRecipe", function(data, cb)
    local restId = tonumber(data.restId) or data.restId
    local rest = ATY_Restaurants_Cache[restId]
    if rest and rest.data and rest.data.menus then
        for _, recipe in ipairs(rest.data.menus) do
            if recipe.label == data.recipeId then
                local isModifier = false
                for catKey, catRecipes in pairs(Config.RecipePresets) do
                    for _, cfgRecipe in ipairs(catRecipes.recipes) do
                        if cfgRecipe.label == recipe.label and cfgRecipe.fryerModifier then
                            isModifier = true
                            break
                        end
                    end
                end
                
                if isModifier then
                    TriggerEvent('aty_restaurant:client:ShowNotification', 'error', _t('notify_prep_board_title') or _t('menu_station_prep'), _t('notify_fryer_modifier_only') or _t('notify_fryer_modifier_only'))
                    cb(1)
                    return
                end
            end
        end
    end
    TriggerServerEvent('aty_restaurant:server:CraftPrepRecipe', data.restId, data.stationId, data.recipeId, data.selectedStages, data.autoDeposit == true)
    cb(1)
end)

-- One-shot payload for the unified Prep Board UI: recipes (with per-ingredient source
-- hints), board contents, the player's inventory counts, and merged item metadata
-- (Config items + custom recipe ingredients, so custom ingredients are placeable too).
RegisterNUICallback("getPrepBoardData", function(data, cb)
    local restId = tonumber(data.restId) or data.restId
    local stationId = data.stationId

    local rest = ATY_Restaurants_Cache[tonumber(restId)] or ATY_Restaurants_Cache[tostring(restId)]
    local menus = (rest and rest.data and rest.data.menus) or {}

    -- Reverse map: cookedItem -> the raw item + how it gets cooked
    local cookedFrom = {}
    local rawOf = {}
    for _, item in ipairs(Config.Items) do
        if item.cookedItem then
            local via = (item.grill and "grill") or (item.fryer and "fryer") or (item.microwave and "microwave") or nil
            if via then cookedFrom[item.cookedItem] = via end
            rawOf[item.cookedItem] = rawOf[item.cookedItem] or item.name
        end
    end

    -- Output map: recipe output item -> producing station
    local recipeOutputs = {}
    for _, r in ipairs(menus) do
        local out = r.outputItem or r.id
        if out then
            local st = r.station and string.lower(r.station) or "prep"
            recipeOutputs[out] = st
        end
    end

    -- Where does an ingredient come from? (shown as a chip in the UI)
    local function SourceOf(itemName)
        local def = Config.ItemMap[itemName]
        if cookedFrom[itemName] then return cookedFrom[itemName] end
        if def then
            if def.grill then return "grill_raw" end        -- raw grillable: cook it first
            if def.fryer then return "fryer_raw" end
            if def.microwave then return "microwave_raw" end
        end
        if recipeOutputs[itemName] then
            local st = recipeOutputs[itemName]
            if st == "drinks" then return "dispenser" end
            if st == "microwave" then return "microwave" end
            return "prep"                                    -- crafted on another board
        end
        if def and def.supplierCategory then return "supplier" end
        return "other"
    end

    -- Recipes for prep boards (everything except pure drink/microwave stations)
    local recipes = {}
    for _, r in ipairs(menus) do
        local st = r.station and string.lower(r.station) or ""
        if st ~= "drinks" and st ~= "microwave" then
            local copy = json.decode(json.encode(r))
            
            -- Inject fryerModifier from config
            for catKey, catRecipes in pairs(Config.RecipePresets) do
                for _, cfgRecipe in ipairs(catRecipes.recipes) do
                    if cfgRecipe.label == copy.label then
                        copy.fryerModifier = cfgRecipe.fryerModifier
                        break
                    end
                end
            end

            if copy.ingredients then
                for _, ing in ipairs(copy.ingredients) do
                    if ing.item and ing.item.id then
                        ing.source = SourceOf(ing.item.id)
                        -- The raw item a cooked ingredient is made from, for the recipe's steps.
                        local raw = rawOf[ing.item.id]
                        if raw then ing.raw = { id = raw, label = Config.GetItemLabel(raw) or raw } end
                    end
                end
            end
            table.insert(recipes, copy)
        end
    end

    -- Merged placeable-item metadata: Config items + any custom recipe ingredient
    local meta = {}
    for _, item in ipairs(Config.Items) do
        meta[item.name] = {
            name = item.name,
            label = Config.GetItemLabel(item.name) or item.name,
            image = item.image,
            icon = item.icon,
            category = item.category or "general",
            propType = item.propType,
            expirySeconds = item.spoilTime,
            grillRaw = (item.grill == true and item.category == "meat") or false,
            source = SourceOf(item.name)
        }
    end
    for _, r in ipairs(menus) do
        if r.ingredients then
            for _, ing in ipairs(r.ingredients) do
                local id = ing.item and ing.item.id
                if id and not meta[id] then
                    meta[id] = {
                        name = id,
                        label = ing.item.label or ing.item.name or id,
                        image = ing.item.image,
                        icon = ing.item.icon,
                        category = "general",
                        expirySeconds = nil,
                        grillRaw = false,
                        source = SourceOf(id)
                    }
                end
            end
        end
    end

    -- Board contents
    local stock = GlobalState.ATY_PrepStock or {}
    local boardKey = tostring(restId) .. "_" .. tostring(stationId)
    local boardItems = stock[boardKey] or {}

    -- Player inventory counts (config + recipe ingredients, server-counted)
    local invCounts = SafeCallback("GetPlayerPrepBoardItemCounts", restId, {}) or {}

    cb({
        recipes = recipes,
        board = boardItems,
        inventory = invCounts,
        itemMeta = meta,
        spoilTime = Config.PrepBoardSpoilTime or 300
    })
end)

-- Storage callbacks have been merged into Freezer callbacks
local posProp = nil
local isPosOpen = false

local isOpeningPos = false

RegisterNetEvent("aty_restaurant:client:OpenOperationalUI", function(restId, mode)
    SetNuiFocus(true, true)
    UI_OPEN = true
    
    if mode == "pos" then
        if isOpeningPos then return end
        isOpeningPos = true

        if posProp and DoesEntityExist(posProp) then
            DetachEntity(posProp, true, true)
            SetEntityAsMissionEntity(posProp, true, true)
            DeleteEntity(posProp)
            posProp = nil
        end
        
        local notepadHash = GetHashKey("aty_notepad")
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        local obj = GetClosestObjectOfType(pos.x, pos.y, pos.z, 3.0, notepadHash, false, false, false)
        while obj ~= 0 and obj ~= nil do
            DetachEntity(obj, true, true)
            SetEntityAsMissionEntity(obj, true, true)
            DeleteEntity(obj)
            obj = GetClosestObjectOfType(pos.x, pos.y, pos.z, 3.0, notepadHash, false, false, false)
        end
        
        isPosOpen = true
        local ped = PlayerPedId()
        AtyLib.LoadAnimDict("missheistdockssetup1clipboard@base")
        if not isPosOpen then
            isOpeningPos = false
            return
        end
        TaskPlayAnim(ped, "missheistdockssetup1clipboard@base", "base", 8.0, 8.0, -1, 49, 0, false, false, false)
        
        local notepadHash = GetHashKey("aty_notepad")
        AtyLib.LoadModel(notepadHash)
        
        if not isPosOpen then
            isOpeningPos = false
            return
        end

        -- Create locally so it can be deleted instantly without network owner issues
        posProp = CreateObject(notepadHash, 0, 0, 0, false, true, true)
        AttachEntityToEntity(posProp, ped, GetPedBoneIndex(ped, 18905), 0.1, 0.02, 0.05, 10.0, 0.0, 0.0, true, true, false, true, 1, true)
        isOpeningPos = false
    end

    SendNUIMessage({
        action = "setLocales",
        locales = Locales
    })
    local live = ATY_Restaurants_Cache and (ATY_Restaurants_Cache[restId] or ATY_Restaurants_Cache[tostring(restId)] or ATY_Restaurants_Cache[tonumber(restId)])
    local settings = live and live.data and live.data.settings
    SendNUIMessage({
        action = "openOperational",
        mode = mode,
        restaurantId = restId,
        themeColor = type(settings) == "table" and type(settings.themeColor) == "string" and settings.themeColor or nil
    })
end)

RegisterNetEvent("aty_restaurant:client:OpenDrinkDispenser", function(restId, stationId)
    local restData = ATY_Restaurants_Cache and (ATY_Restaurants_Cache[restId] or ATY_Restaurants_Cache[tostring(restId)]) or nil
    if restData then
        UI_OPEN = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = "setLocales",
            locales = Locales
        })
        SendNUIMessage({
            action = "openDrinkDispenser",
            restId = restId,
            stationId = stationId,
            itemConfig = Config.Items,
            recipes = restData.data and restData.data.menus or {},
            autoDrinks = Config.DrinkDispenser and Config.DrinkDispenser.Drinks or {},
            autoRecipes = Config.DrinkDispenser and Config.DrinkDispenser.Recipes or {},
            autoIngredients = Config.DrinkDispenser and Config.DrinkDispenser.DefaultIngredients or {}
        })
    end
end)

RegisterNetEvent("aty_restaurant:client:OpenEspressoMachine", function(restId, stationId)
    local restData = ATY_Restaurants_Cache and (ATY_Restaurants_Cache[restId] or ATY_Restaurants_Cache[tostring(restId)]) or nil
    if restData then
        UI_OPEN = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = "setLocales",
            locales = Locales
        })
        local machineData = GlobalState.ATY_EspressoMachines and GlobalState.ATY_EspressoMachines[stationId] or { water = 100, beans = 100, milk = 100, dirt = 0 }
        SendNUIMessage({
            action = "openEspressoMachine",
            restaurantId = restId,
            stationId = stationId,
            machineData = machineData
        })
    end
end)


RegisterNetEvent("aty_restaurant:client:OpenPrepBoard", function(restId, stationId)
    local restData = ATY_Restaurants_Cache and (ATY_Restaurants_Cache[restId] or ATY_Restaurants_Cache[tostring(restId)]) or nil
    if restData then
        UI_OPEN = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = "setLocales",
            locales = Locales
        })
        SendNUIMessage({
            action = "openPrepBoard",
            restId = restId,
            stationId = stationId
        })
    end
end)

function ShowNotification(type, title, message)
    if GetResourceState("aty_lib") == "started" then
        if SharedLib and SharedLib.Notify then
            local msg = title and (title .. " - " .. (message or "")) or (message or "")
            SharedLib.Notify(msg, type)
            return
        end
    end
    -- Fallback if aty_lib is not running
    SendNUIMessage({
        action = "showToast",
        type = type,
        title = title,
        message = message,
        duration = 5000
    })
end

exports('ShowNotification', ShowNotification)

RegisterNetEvent("aty_restaurant:client:ShowNotification", function(type, title, message)
    ShowNotification(type, title, message)
end)

-- API Callbacks for Vue
RegisterNUICallback("getDispenserData", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("getDispenserData", data)
        cb(result or {})
    end)
end)

RegisterNUICallback("getDispenserUpgradeData", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("getDispenserUpgradeData", data)
        cb(result or { level = 1 })
    end)
end)

RegisterNUICallback("refillDispenser", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("refillDispenser", data)
        cb(result or { success = false })
    end)
end)

RegisterNUICallback("dispenseDrink", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("dispenseDrink", data)
        cb(result or { success = false })
    end)
end)

RegisterNUICallback("pourDrink", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("pourDrink", data)
        cb(result or { success = false })
    end)
end)

RegisterNUICallback("upgradeDispenser", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("upgradeDispenser", data)
        cb(result or { success = false })
    end)
end)

RegisterNUICallback("espressoAction", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("espressoAction", data)
        cb(result or { success = false })
    end)
end)

RegisterNUICallback("getEspressoData", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("getEspressoData", data)
        cb(result or {})
    end)
end)

RegisterNUICallback("brewEspresso", function(data, cb)
    TriggerServerEvent('aty_restaurant:server:BrewEspresso', data.restId, data.stationId, data.coffeeType)
    cb("ok")
end)

RegisterNUICallback("takeEspresso", function(data, cb)
    TriggerServerEvent('aty_restaurant:server:TakeEspresso', data.restId, data.stationId)
    cb("ok")
end)

RegisterNUICallback("getEspressoStation", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("GetEspressoStation", data.restId, data.stationId)
        cb(result or {})
    end)
end)


RegisterNUICallback("getMenu", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("getMenu", data)
        cb(result or {})
    end)
end)

RegisterNUICallback("getDashboardStats", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("getDashboardStats", data)
        cb(result or {})
    end)
end)

RegisterNUICallback("fetchInitData", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:FetchInitData", data.restaurantId)
    cb("ok")
end)

RegisterNUICallback("getPlayerData", function(data, cb)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local streetHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local streetName = GetStreetNameFromHashKey(streetHash)
    
    local playerName = SafeCallback("getPlayerData", {})
    if not playerName then playerName = "Citizen" end
    
    cb({
        name = playerName,
        street = streetName ~= "" and streetName or "Unknown Street"
    })
end)

RegisterNUICallback("manageCompanyFunds", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("manageCompanyFunds", data)
        cb(result or false)
    end)
end)

RegisterNUICallback("buyDeliveryVehicle", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("buyDeliveryVehicle", data)
        cb(result)
    end)
end)

RegisterNUICallback("sellDeliveryVehicle", function(data, cb)
    CreateThread(function()
        local result = SafeCallback("sellDeliveryVehicle", data)
        cb(result)
    end)
end)

RegisterNUICallback("spawnDeliveryVehicle", function(data, cb)
    CreateThread(function()
        local result = SafeCallback("spawnDeliveryVehicle", data)
        if result and result.in_garage == false then
            TriggerEvent("aty_restaurant:client:SpawnDeliveryVehicle", data.restId, result.model, result.spawnData, result.fuel)
        end
        cb(result)
    end)
end)

RegisterNUICallback("recallDeliveryVehicle", function(data, cb)
    CreateThread(function()
        local result = SafeCallback("recallDeliveryVehicle", data)
        cb(result)
    end)
end)

RegisterNUICallback("aty_restaurant:client:GetCustomerActiveOrder", function(data, cb)
    CreateThread(function()
        local result = SafeCallback("aty_restaurant:server:GetCustomerActiveOrder", data)
        cb(result)
    end)
end)

RegisterNUICallback("submitRestaurantRating", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:SubmitRating", data.restaurantId, data.rating)
    cb(1)
end)

RegisterNUICallback("placeOrder", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:PlaceOrder", data)
    cb("ok")
end)

RegisterNUICallback("updateOrderStatus", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:UpdateOrderStatus", data)
    cb("ok")
end)

-- Owner-approved orders. The server re-checks that the caller is clocked in at that
-- restaurant, so these are safe to expose to the KDS.
RegisterNUICallback("approveOrder", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:ApproveOrder", data.orderId, data.restaurantId)
    cb("ok")
end)

RegisterNUICallback("rejectOrder", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:RejectOrder", data.orderId, data.restaurantId)
    cb("ok")
end)

RegisterNUICallback("proposeOrderPrice", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:ProposeOrderPrice", data.orderId, data.restaurantId, data.newPrice)
    cb("ok")
end)

RegisterNUICallback("hireEmployee", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:HireEmployee", data)
    cb("ok")
end)

RegisterNUICallback("fireEmployee", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:FireEmployee", data)
    cb("ok")
end)

RegisterNUICallback("giveEmployeeBonus", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:GiveEmployeeBonus", data)
    cb("ok")
end)

RegisterNUICallback("promoteEmployee", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:PromoteEmployee", data)
    cb("ok")
end)



RegisterNUICallback("respondToJobOffer", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:RespondToJobOffer", data)
    SetNuiFocus(false, false)
    cb("ok")
end)

RegisterNUICallback("setRestaurantPin", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("SetRestaurantPin", data)
        cb(result or { success = false })
    end)
end)

RegisterNUICallback("validatePin", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("ValidatePin", data)
        cb(result or { success = false })
    end)
end)

RegisterNUICallback("changePin", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("ChangePin", data)
        cb(result or { success = false })
    end)
end)

-- Menu Tab Callbacks (getMenu is already registered above, no duplicate needed)

RegisterNUICallback("createMenuItem", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("createMenuItem", data)
        cb(result or false)
    end)
end)

RegisterNUICallback("updateMenuItem", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("updateMenuItem", data)
        cb(result or false)
    end)
end)

RegisterNUICallback("deleteMenuItem", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("deleteMenuItem", data)
        cb(result or false)
    end)
end)

RegisterNUICallback("toggleMenuStock", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("toggleMenuStock", data)
        cb(result or false)
    end)
end)

-- Settings Tab Callbacks
RegisterNUICallback("getSettings", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("getSettings", data)
        cb(result or {})
    end)
end)

-- Employees tab: persist the rank/permission matrix (server callback already exists in dashboard.lua).
RegisterNUICallback("updateRanks", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("updateRanks", data)
        cb(result or false)
    end)
end)

RegisterNUICallback("saveSettings", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("saveSettings", data)
        cb(result or false)
    end)
end)

RegisterNUICallback("updateRestaurantState", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("updateRestaurantState", data)
        cb(result or false)
    end)
end)

-- Supply Chain Callbacks
RegisterNUICallback("getSupplyData", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("getSupplyData", data)
        cb(result or {})
    end)
end)

RegisterNUICallback("trashSupplyItem", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("trashSupplyItem", data)
        cb(result or false)
    end)
end)

RegisterNUICallback("placeWholesaleOrder", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("placeWholesaleOrder", data)
        cb(result or false)
    end)
end)

RegisterNetEvent("aty_restaurant:client:ReceiveJobOffer", function(offerData)
    SendNUIMessage({
        action  = "setLocales",
        locales = Locales
    })
    SendNUIMessage({
        action  = "showJobOffer",
        payload = offerData
    })
    SetNuiFocus(true, true)
end)

-- Sync Listeners for Vue Reactivity
ClientActiveOrders = {}

RegisterNetEvent("aty_restaurant:client:SyncOrders", function(orders)
    ClientActiveOrders = orders or {}
    SendNUIMessage({
        action = "syncOrders",
        orders = orders
    })
end)

RegisterNetEvent("aty_restaurant:client:SyncEmployees", function(employees)
    SendNUIMessage({
        action = "syncEmployees",
        employees = employees
    })
end)

RegisterNetEvent("aty_restaurant:client:ReceiveInitData", function(data)
    if data and data.orders then
        ClientActiveOrders = data.orders
    end
    SendNUIMessage({
        action = "initData",
        data = data
    })
end)

RegisterNetEvent("aty_restaurant:client:OpenAdminMenu", function()
    ToggleManagementUI(true, nil, true)
    SendNUIMessage({
        action = "openAdmin",
        restaurants = ATY_Restaurants_Cache,
        grillModels = Config.GrillModels or {},
        purchasesDisabled = Config.DisablePurchases == true
    })
end)

RegisterNetEvent("aty_restaurant:client:StationCreated", function(restId, station)
    SendNUIMessage({
        action = "stationCreated",
        restId = restId,
        station = station
    })
end)

RegisterNUICallback("startZoneDrawing", function(data, cb)
    SetNuiFocus(false, false)
    StartDrawingZone(function(points)
        SetNuiFocus(true, true)
        cb(points)
    end)
end)

local pendingPromptPromise = nil

RegisterNUICallback("promptResult", function(data, cb)
    if pendingPromptPromise then
        pendingPromptPromise:resolve(data.result)
        pendingPromptPromise = nil
    end
    cb(1)
end)

RegisterNUICallback("startDUIPlacement", function(data, cb)
    SetNuiFocus(false, false)
    TriggerEvent("aty_restaurant:client:startDUIPlacement", data.restId, data.type, function(...)
        SetNuiFocus(true, true)
        cb(...)
    end)
end)

RegisterNUICallback("startStationPlacement", function(data, cb)
    local stype = data.type
    local modelName = "prop_choc_box_1"
    
    if Config.StationTypes and Config.StationTypes[stype] and Config.StationTypes[stype].model then
        modelName = Config.StationModel(stype, { model = data.model }) or Config.StationTypes[stype].model
    end
    
    SetNuiFocus(false, false)
    
    Citizen.CreateThread(function()
        local maxSlots = 0
        if Config.StationTypes[stype] and Config.StationTypes[stype].maxSlots then
            maxSlots = Config.StationTypes[stype].maxSlots
        end

        local placedCoords = nil
        local p = promise.new()
        
        if stype == "seat" then
            StartPlacingSeat(function(coords)
                p:resolve(coords)
            end)
        elseif data.spawnProp == false and stype ~= "orderboard" then
            StartBlipPlacement(function(coords)
                if coords then
                    local heading = GetEntityHeading(PlayerPedId())
                    p:resolve({x = coords.x, y = coords.y, z = coords.z, w = heading, h = heading})
                else
                    p:resolve(nil)
                end
            end)
        else
            StartPlacingStation(modelName, function(propCoords)
                if not propCoords then
                    p:resolve(nil)
                    return
                end
                
                if stype == "orderboard" then
                    p:resolve(propCoords)
                    return
                end

                -- Prop'u geçici olarak göster ki Target'ı ayarlarken referans alabilsin
                local hash = GetHashKey(modelName)
                AtyLib.LoadModel(hash)
                local zOff = 0.0
                if Config.StationTypes and Config.StationTypes[stype] and Config.StationTypes[stype].zOffset then
                    zOff = Config.StationTypes[stype].zOffset
                end
                local tempRefProp = CreateObjectNoOffset(hash, propCoords.x, propCoords.y, propCoords.z + zOff, false, false, false)
                SetEntityHeading(tempRefProp, (propCoords.w or 0.0) + 0.0)
                FreezeEntityPosition(tempRefProp, true)
                SetEntityCollision(tempRefProp, true, true)
                SetEntityAlpha(tempRefProp, 200, false)
                
                TriggerEvent("aty_restaurant:client:ShowNotification", "info", _t('ui_open_target_placement'), _t('ui_open_model_placed_now_place_the_interaction'))
                
                -- Şimdi Target'ı (Blip) yerleştir
                StartBlipPlacement(function(targetCoords)
                    if tempRefProp and DoesEntityExist(tempRefProp) then
                        DeleteEntity(tempRefProp)
                    end
                    
                    if targetCoords then
                        local heading = GetEntityHeading(PlayerPedId())
                        p:resolve({
                            x = targetCoords.x, 
                            y = targetCoords.y, 
                            z = targetCoords.z, 
                            w = heading, 
                            h = heading,
                            propCoords = {
                                x = propCoords.x,
                                y = propCoords.y,
                                z = propCoords.z,
                                w = propCoords.w
                            }
                        })
                    else
                        p:resolve(nil)
                    end
                end)
            end)
        end
        
        placedCoords = Citizen.Await(p)
        
        if placedCoords then
            placedCoords.spawnProp = data.spawnProp or stype == "seat"
            placedCoords.isDecorative = data.isDecorative or false
            -- Only a listed grill model is remembered; the default needs no entry.
            if stype == "grill" and data.spawnProp and Config.StationModel("grill", { model = data.model }) == data.model
                and data.model ~= Config.StationTypes.grill.model then
                placedCoords.model = data.model
            end
        end
        
        local tempProp = nil
        if placedCoords and placedCoords.spawnProp then
            local hash = GetHashKey(modelName)
            AtyLib.LoadModel(hash)
            local zOff = 0.0
            if Config.StationTypes and Config.StationTypes[stype] and Config.StationTypes[stype].zOffset then
                zOff = Config.StationTypes[stype].zOffset
            end
            
            local pc = placedCoords.propCoords or placedCoords
            local pHeading = (placedCoords.propCoords and placedCoords.propCoords.w) or (placedCoords.h or placedCoords.w or 0.0)
            
            tempProp = CreateObjectNoOffset(hash, pc.x, pc.y, pc.z + zOff, false, false, false)
            SetEntityHeading(tempProp, pHeading + 0.0)
            FreezeEntityPosition(tempProp, true)
            SetEntityCollision(tempProp, true, true)
            SetEntityDrawOutlineColor(255, 255, 0, 255)
            SetEntityDrawOutline(tempProp, true)
        end

        -- The spawned pizza oven bakes on its own decks (client/main.lua): no slots to place.
        local ownOvenDecks = stype == "pizza_oven" and placedCoords and placedCoords.spawnProp
            and modelName == "aty_pizza_oven"
        if placedCoords and maxSlots > 0 and not placedCoords.isDecorative and stype ~= "beverage_dispenser" and not ownOvenDecks then
            local wantsProps = true
                local propModel = "prop_cs_steak"
                if stype == "grill" then
                    propModel = "aty_patty_raw"
                elseif stype == "fryer" then
                    propModel = "aty_fryer_basket"
                elseif stype == "beverage_dispenser" then
                    propModel = "prop_plastic_cup_02"
                elseif stype == "pizza_oven" then
                    propModel = "aty_pizza_deck"
                end
                
                placedCoords.props = {}
                for i = 1, maxSlots do
                    TriggerEvent("aty_restaurant:client:ShowNotification", "info", _t('builder_placement_title'), _t('ui_open_place_slot') .. i .. " / " .. maxSlots .. _t('ui_open_right_click_to_finish_skip'))
                    
                    Citizen.Wait(250)
                    local pProp = promise.new()
                    StartPlacingStation(propModel, function(c)
                        pProp:resolve(c)
                    end, false, false, true, stype == "grill" and Config.GrillAllowsPan(placedCoords))
                    local slotCoords = Citizen.Await(pProp)
                    
                    if slotCoords then
                        table.insert(placedCoords.props, {
                            x = slotCoords.x,
                            y = slotCoords.y,
                            z = slotCoords.z,
                            h = slotCoords.w or 0.0,
                            w = slotCoords.w or 0.0
                        })
                    else
                        break
                    end
                end
        end
        
        if DoesEntityExist(tempProp) then
            DeleteEntity(tempProp)
        end
        
        SetNuiFocus(true, true)
        cb(placedCoords or false)
    end)
end)

RegisterNUICallback("repositionStation", function(data, cb)
    local station = data.station
    local restId = data.restId
    local stype = station.type
    local isDui = stype:find("dui_") ~= nil
    local isProp = false
    
    if not isDui then
        if station.spawnProp ~= nil then
            isProp = station.spawnProp
        elseif station.coords and station.coords.spawnProp ~= nil then
            isProp = station.coords.spawnProp
        end
    end

    local modelName = "prop_choc_box_1"
    if Config.StationTypes and Config.StationTypes[stype] and Config.StationTypes[stype].model then
        modelName = Config.StationModel(stype, station.coords) or Config.StationTypes[stype].model
    end
    
    SetNuiFocus(false, false)
    
    Citizen.CreateThread(function()
        local placedCoords = nil
        local p = promise.new()
        
        if isDui then
            TriggerEvent("aty_restaurant:client:DestroyDuiStation", station.id)
            
            TriggerEvent("aty_restaurant:client:startDUIPlacement", restId, stype:gsub("dui_", ""), function(coords)
                p:resolve(coords)
            end, station)
        elseif stype == "seat" then
            StartPlacingSeat(function(coords)
                p:resolve(coords)
            end)
        elseif isProp == false and stype ~= "orderboard" then
            StartBlipPlacement(function(coords)
                if coords then
                    local heading = GetEntityHeading(PlayerPedId())
                    p:resolve({x = coords.x, y = coords.y, z = coords.z, w = heading, h = heading})
                else
                    p:resolve(nil)
                end
            end)
        else
            -- Straight to the gizmo where the prop stands now; the real prop is hidden meanwhile.
            local c = station.coords or {}
            local at = c.propCoords or ((c.x and c) or nil)
            local realProp = station.id and ATY_GetStationProp and ATY_GetStationProp(station.id) or nil
            if at and realProp and DoesEntityExist(realProp) then SetEntityVisible(realProp, false, false) end
            StartPlacingStation(modelName, function(coords)
                if realProp and DoesEntityExist(realProp) then SetEntityVisible(realProp, true, false) end
                p:resolve(coords)
            end, false, false, true, nil, at and { x = at.x, y = at.y, z = at.z, w = at.w or c.h or c.w or 0.0 } or nil)
        end

        placedCoords = Citizen.Await(p)

        if placedCoords and not isDui then
            placedCoords.spawnProp = isProp or stype == "seat"
            -- Moving a grill keeps the model it was placed as.
            if station.coords and station.coords.model then placedCoords.model = station.coords.model end
            if station.coords and station.coords.isDecorative then placedCoords.isDecorative = true end
        end
        
        local maxSlots = 0
        if Config.StationTypes[stype] and Config.StationTypes[stype].maxSlots then
            maxSlots = Config.StationTypes[stype].maxSlots
        end
        
        -- The old slot positions belong to the old place, or a moved grill would keep cooking
        -- where it used to stand: a spawned prop carries them along (below), any other
        -- station is asked for them again.
        -- The spawned pizza oven bakes on its own decks (client/main.lua): no slots to place.
        local ownOvenDecks = stype == "pizza_oven" and placedCoords and placedCoords.spawnProp
            and modelName == "aty_pizza_oven"

        -- A spawned prop takes its slots along: the same shift and turn as the prop itself, so
        -- the move is done when it is confirmed. Asking for every slot again after the gizmo
        -- read as finished, and backing out of that first slot undid the whole move.
        local oldSlots = station.coords and station.coords.props
        local carried = false
        if placedCoords and not isDui and isProp and type(oldSlots) == "table" and #oldSlots > 0 then
            local c = station.coords
            local old = c.propCoords or c
            local oldH = ((c.propCoords and c.propCoords.w) or c.h or c.w or 0.0) + 0.0
            local newH = (placedCoords.w or placedCoords.h or 0.0) + 0.0
            local turn = newH - oldH
            local cs, sn = math.cos(math.rad(turn)), math.sin(math.rad(turn))
            placedCoords.props = {}
            for _, s in ipairs(oldSlots) do
                local dx, dy = (s.x or old.x) - old.x, (s.y or old.y) - old.y
                local h = ((s.h or s.w or 0.0) + turn) % 360.0
                placedCoords.props[#placedCoords.props + 1] = {
                    x = placedCoords.x + dx * cs - dy * sn,
                    y = placedCoords.y + dx * sn + dy * cs,
                    z = placedCoords.z + ((s.z or old.z) - old.z),
                    h = h, w = h,
                }
            end
            carried = true
        end

        if placedCoords and not isDui and maxSlots > 0 and stype ~= "beverage_dispenser"
            and not (station.coords and station.coords.isDecorative) and not ownOvenDecks and not carried then
            -- While the slots are placed the station stands where it is being moved to, and its
            -- old prop is hidden. Nothing is saved until the whole move is confirmed, so a
            -- cancel leaves the station exactly where it was.
            local realProp = station.id and ATY_GetStationProp and ATY_GetStationProp(station.id) or nil
            local movedProp = nil
            if placedCoords.spawnProp then
                local hash = GetHashKey(modelName)
                AtyLib.LoadModel(hash)
                local zOff = (Config.StationTypes[stype] and Config.StationTypes[stype].zOffset) or 0.0
                local pc = placedCoords.propCoords or placedCoords
                local ph = (placedCoords.propCoords and placedCoords.propCoords.w) or (placedCoords.h or placedCoords.w or 0.0)
                movedProp = CreateObjectNoOffset(hash, pc.x, pc.y, pc.z + zOff, false, false, false)
                SetEntityHeading(movedProp, ph + 0.0)
                SetEntityRotation(movedProp, 0.0, 0.0, ph + 0.0, 2, true)
                SetEntityDynamic(movedProp, false)
                FreezeEntityPosition(movedProp, true)
                SetEntityCollision(movedProp, true, true)
                SetEntityDrawOutlineColor(255, 255, 0, 255)
                SetEntityDrawOutline(movedProp, true)
                SetModelAsNoLongerNeeded(hash)
                if realProp then SetEntityVisible(realProp, false, false) end
            end
            local cancelledMove = false

            local propModel = "prop_cs_steak"
            if stype == "grill" then
                propModel = "aty_patty_raw"
            elseif stype == "fryer" then
                propModel = "aty_fryer_basket"
            elseif stype == "beverage_dispenser" then
                propModel = "prop_plastic_cup_02"
            elseif stype == "pizza_oven" then
                propModel = "aty_pizza_deck"
            end
            
            placedCoords.props = {}
            for i = 1, maxSlots do
                TriggerEvent("aty_restaurant:client:ShowNotification", "info", _t('builder_placement_title'), _t('ui_open_place_slot') .. i .. " / " .. maxSlots .. _t('ui_open_right_click_to_finish_skip'))
                
                Citizen.Wait(250)
                local pProp = promise.new()
                StartPlacingStation(propModel, function(c)
                    pProp:resolve(c)
                end, false, false, false, stype == "grill" and Config.GrillAllowsPan(placedCoords))
                local slotCoords = Citizen.Await(pProp)
                
                if slotCoords then
                    table.insert(placedCoords.props, {
                        x = slotCoords.x,
                        y = slotCoords.y,
                        z = slotCoords.z,
                        h = slotCoords.w or 0.0,
                        w = slotCoords.w or 0.0
                    })
                else
                    -- Cancelling before a single slot was placed backs out of the whole move;
                    -- cancelling after some were placed ends the list early, as it always did.
                    if i == 1 then cancelledMove = true end
                    break
                end
            end

            if movedProp and DoesEntityExist(movedProp) then DeleteEntity(movedProp) end
            if realProp and DoesEntityExist(realProp) then SetEntityVisible(realProp, true, false) end
            if cancelledMove then placedCoords = nil end
        end
        
        SetNuiFocus(true, true)
        
        cb(placedCoords or false)
    end)
end)

RegisterNUICallback("locateStation", function(data, cb)
    local coords = data.coords
    if coords and coords.coords then coords = coords.coords end
    
    -- Handle DUI coordinates (which use .pos instead of direct .x, .y, .z)
    if coords and coords.pos then
        coords = coords.pos
    end
    
    if not coords or type(coords) ~= "table" or not coords.x then return cb(false) end
    
    SetNuiFocus(false, false)
    
    Citizen.CreateThread(function()
        local locating = true
        TriggerEvent("aty_restaurant:client:ShowNotification", "info", _t('notify_preview_title', _t('notify_preview_title')), _t('notify_preview_sub', _t('notify_preview_sub')))
        
        while locating do
            Citizen.Wait(0)

            DisableControlAction(0, 199, true) -- ESC / Pause (prevent pause menu; ESC still cancels below)
            DisableControlAction(0, 200, true) -- ESC / Pause (prevent pause menu; ESC still cancels below)

            -- Smooth up and down motion using sine wave
            local zOffset = math.sin(GetGameTimer() / 150.0) * 0.4
            
            -- Draw a visible arrow marker above the station
            DrawMarker(2, coords.x, coords.y, coords.z + 1.0 + zOffset, 
                       0.0, 0.0, 0.0, 
                       180.0, 0.0, 0.0, 
                       0.5, 0.5, 0.5, 
                       16, 185, 129, 200, -- emerald color
                       true, true, 2, false, nil, nil, false)
                       
            if IsControlJustReleased(0, 177) or IsControlJustReleased(0, 200) or IsDisabledControlJustReleased(0, 177) or IsDisabledControlJustReleased(0, 200) then
                locating = false
            end
        end
        SetNuiFocus(true, true)
        cb(true)
    end)
end)

RegisterNUICallback("confirmPurchase", function(data, cb)
    local restId = tonumber(data.restId) or data.restId
    SetNuiFocus(false, false)
    if restId then
        TriggerServerEvent("aty_restaurant:server:BuyRestaurant", restId)
    end
    cb("ok")
end)


RegisterNUICallback("spawnTempProp", function(data, cb)
    local modelName = "prop_choc_box_1"
    
    if Config.StationTypes and Config.StationTypes[data.type] and Config.StationTypes[data.type].model then
        modelName = Config.StationModel(data.type, data.coords) or Config.StationTypes[data.type].model
    end
    
    local hash = GetHashKey(modelName)
    AtyLib.LoadModel(hash)
    local c = data.coords
    if c and c.pos then c = c.pos end
    
    local zOff = 0.0
    if Config.StationTypes and Config.StationTypes[data.type] and Config.StationTypes[data.type].zOffset then
        zOff = Config.StationTypes[data.type].zOffset
    end
    
    local pc = c.propCoords or c
    local pHeading = (c.propCoords and c.propCoords.w) or (c.h or c.w or 0.0)
    
    local prop = CreateObjectNoOffset(hash, pc.x, pc.y, pc.z + zOff, false, false, false)
    SetEntityHeading(prop, pHeading + 0.0)
    SetEntityRotation(prop, 0.0, 0.0, pHeading + 0.0, 2, true)
    SetEntityDynamic(prop, false)
    FreezeEntityPosition(prop, true)
    SetEntityAlpha(prop, 200, false) -- Slightly translucent to indicate it's temporary
    SetModelAsNoLongerNeeded(hash)
    
    TempBuilderProps[data.id] = prop
    cb("ok")
end)

RegisterNUICallback("deleteTempProp", function(data, cb)
    if TempBuilderProps[data.id] then
        DeleteEntity(TempBuilderProps[data.id])
        TempBuilderProps[data.id] = nil
    end
    cb("ok")
end)

RegisterNUICallback("clearTempProps", function(data, cb)
    for k, v in pairs(TempBuilderProps) do
        DeleteEntity(v)
    end
    TempBuilderProps = {}
    cb("ok")
end)

RegisterNUICallback("createStation", function(data, cb)
    local res = AtyLib.TriggerCallback("createStation", data)
    cb(res or { success = false })
end)

RegisterNUICallback("deleteStation", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:DeleteStation", data.restId, data.stationId)
    cb("ok")
end)

RegisterNUICallback("deleteRestaurantAll", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:DeleteEntireRestaurant", data.restId)
    cb("ok")
end)

RegisterNUICallback("unsealRestaurant", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:UnsealRestaurant", data.restId)
    cb("ok")
end)

RegisterNUICallback("fetchStashItems", function(data, cb)
    local items = AtyLib.TriggerCallback("FetchStashData", data.stationId)
    cb(items)
end)

-- Admin shortcut into a restaurant's own management panel. The admin menu has to be
-- closed first or the two UIs fight over NUI focus. The server re-checks that the caller
-- is actually an admin, so this is not a way in for anyone else.
RegisterNUICallback("adminOpenManagement", function(data, cb)
    local restId = tonumber(data.restId)
    cb("ok")
    if not restId then return end
    ToggleManagementUI(false)
    Wait(150)
    TriggerServerEvent("aty_restaurant:server:RequestOpenManagementUI", restId)
end)

RegisterNUICallback("sellRestaurant", function(data, cb)
    cb(SafeCallback("sellRestaurant", data, { success = false }))
end)

RegisterNUICallback("createRestaurant", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:CreateRestaurant", data.name, data.price, data.points, data.stations, data.blip, data.drivethru, data.delivery_coords, data.vehicle_spawn, data.npc_spawn, data.npc_walk, data.propDeleterPoints, data.propDeleterModels, data.requiredJob, data.purchasable, data.allowRecipeCreation)
    cb("ok")
end)

RegisterNUICallback("editRestaurant", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:EditRestaurant", data.restId, data.name, data.price, data.blip, data.stations, data.points, data.drivethru, data.delivery_coords, data.vehicle_spawn, data.npc_spawn, data.npc_walk, data.propDeleterPoints, data.propDeleterModels, data.requiredJob, data.purchasable, data.allowRecipeCreation)
    cb("ok")
end)

RegisterNUICallback("startBlipPlacement", function(data, cb)
    SetNuiFocus(false, false)
    StartBlipPlacement(function(coords)
        SetNuiFocus(true, true)
        if coords then
            cb({x = coords.x, y = coords.y, z = coords.z})
        else
            cb(false)
        end
    end)
end)

RegisterNUICallback("startVehiclePlacement", function(data, cb)
    SetNuiFocus(false, false)
    StartPlacingStation("speedo", function(coords)
        SetNuiFocus(true, true)
        if coords then
            cb({x = coords.x, y = coords.y, z = coords.z, h = coords.w, w = coords.w})
        else
            cb(false)
        end
    end, true)
end)

RegisterNUICallback("startNpcSpawnPlacement", function(data, cb)
    SetNuiFocus(false, false)
    StartPlacingStation("a_m_y_business_01", function(coords)
        SetNuiFocus(true, true)
        if coords then
            cb({x = coords.x, y = coords.y, z = coords.z, h = coords.w, w = coords.w})
        else
            cb(false)
        end
    end, false, true)
end)

RegisterNUICallback("startNpcWalkPlacement", function(data, cb)
    SetNuiFocus(false, false)
    StartPlacingStation("a_m_y_business_01", function(coords)
        SetNuiFocus(true, true)
        if coords then
            cb({x = coords.x, y = coords.y, z = coords.z, h = coords.w, w = coords.w})
        else
            cb(false)
        end
    end, false, true)
end)

-- Payment Modal Actions
RegisterNUICallback("getNearbyPlayers", function(data, cb)
    local players = lib.getNearbyPlayers(GetEntityCoords(cache.ped), 5.0, false)
    local playerIds = {}
    for _, p in ipairs(players) do
        if p.id ~= cache.playerId then
            table.insert(playerIds, GetPlayerServerId(p.id))
        end
    end
    
    if #playerIds > 0 then
        local names = AtyLib.TriggerCallback("GetPlayerNames", playerIds)
        cb(names)
    else
        cb({})
    end
end)

RegisterNUICallback("sendPaymentRequest", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:SendPaymentRequest", data)
    cb("ok")
end)

RegisterNUICallback("respondToPayment", function(data, cb)
    TriggerServerEvent("aty_restaurant:server:RespondToPayment", data)
    cb("ok")
end)

RegisterNetEvent("aty_restaurant:client:ShowPaymentRequest", function(data)
    SendNUIMessage({
        action = "showCustomerPayment",
        restId = data.restaurantId,
        restaurantName = data.restaurantName,
        orderData = data.orderData,
        totalPrice = data.totalPrice,
        employeeId = data.employeeId
    })
    SetNuiFocus(true, true)
end)

RegisterNUICallback("startPouringTimer", function(data, cb)
    SetNuiFocus(false, false)
    if lib.progressBar({
        duration = 5000,
        label = _t('progress_pouring', _t('progress_pouring')),
        useWhileDead = false,
        canCancel = false,
        disable = { move = true },
        anim = { dict = 'mini@repair', clip = 'fixing_a_ped' }
    }) then
        -- Action completes
    end
    cb("ok")
end)

-- =====================================================================
-- ADVANCED TUTORIAL SYSTEM (WORLD PHASE)
-- =====================================================================
local tutorialPhase = 'tablet'
local worldTipsSeen = {}

RegisterNUICallback('updateTutorialPhase', function(data, cb)
    tutorialPhase = data.phase
    worldTipsSeen = data.seen or {}
    cb('ok')
end)

CreateThread(function()
    Wait(600) -- stagger: offset from other 1000ms loops
    while true do
        Wait(1000)
        if tutorialPhase == 'world' then
            local pCoords = GetEntityCoords(PlayerPedId())
            for restId, rest in pairs(ATY_Restaurants_Cache or {}) do
                for _, station in ipairs(rest.stations or {}) do
                    if (station.type == 'grill' or station.type == 'fryer' or station.type == 'prep_board') and not station.spawnProp then
                        if not worldTipsSeen[station.type] then
                            local sCoords = vec3(station.coords.x, station.coords.y, station.coords.z)
                            if #(pCoords - sCoords) < 3.0 then
                                local title = ''
                                local content = ''
                                if station.type == 'grill' then
                                    title = _t('tutorial_grill_title', _t('menu_station_grill'))
                                    content = _t('tutorial_grill_content', 'This is the grill! You can cook raw patties or meat here. Be careful not to burn them.')
                                elseif station.type == 'fryer' then
                                    title = _t('tutorial_fryer_title', _t('tutorial_fryer_title'))
                                    content = _t('tutorial_fryer_content', 'This is the fryer! You can prepare items like raw potatoes and onion rings in hot oil here.')
                                elseif station.type == 'prep_board' then
                                    title = _t('tutorial_prep_board_title', _t('menu_station_prep'))
                                    content = _t('tutorial_prep_board_content', 'You combine cooked items (patties, potatoes) with bread and other ingredients here to prepare the final order.')
                                end

                                SendNUIMessage({
                                    action = 'showContextualTip',
                                    title = title,
                                    content = content,
                                    stationType = station.type
                                })
                                
                                worldTipsSeen[station.type] = true
                                SendNUIMessage({
                                    action = 'markWorldTipSeen',
                                    stationType = station.type
                                })
                            end
                        end
                    end
                end
            end
        end
    end
end)

RegisterNetEvent("aty_restaurant:client:OpenMicrowave", function(restId, station)
    local restData = ATY_Restaurants_Cache and (ATY_Restaurants_Cache[restId] or ATY_Restaurants_Cache[tostring(restId)]) or nil
    if restData then
        UI_OPEN = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = "setLocales",
            locales = Locales
        })
        SendNUIMessage({
            action = "openMicrowave",
            restId = restId,
            stationId = station.id
        })
    end
end)

RegisterNUICallback("getMicrowaveData", function(data, cb)
    local restId = tonumber(data.restId) or data.restId
    local stationId = tonumber(data.stationId) or data.stationId
    
    local station = AtyLib.TriggerCallback("GetMicrowaveStation", restId, stationId)
    
    local restaurants = ATY_Restaurants_Cache or {}
    local rest = restaurants[restId] or restaurants[tostring(restId)]
    
    -- Get player's microwaveable inventory items
    local invItems = {}
    local inventory = AtyLib.TriggerCallback("GetPlayerFreezerItemCounts") or {}
    for name, count in pairs(inventory) do
        if count > 0 and Config.IsMicrowaveItem(name) then
            table.insert(invItems, {
                id = name,
                name = Config.GetItemLabel(name) or name,
                count = count,
                image = Config.ItemMap[name] and Config.ItemMap[name].image
            })
        end
    end
    
    -- Get custom microwave recipes
    local recipes = {}
    if rest and rest.data and rest.data.menus then
        for _, recipe in ipairs(rest.data.menus) do
            if tostring(recipe.station or ""):lower() == "microwave" then
                table.insert(recipes, recipe)
            end
        end
    end

    -- One catalogue the UI can render directly: what each recipe NEEDS, what it MAKES, and
    -- whether the player can start it right now. Previously the panel hardcoded its own
    -- copy of the standard recipes (a second source of truth that drifted from the config)
    -- and showed no ingredients at all, so players could not tell what was cookable.
    local have = {}
    for name, count in pairs(inventory) do have[name] = count end

    local function entry(id, label, image, power, time, needs, makesId, isCustom)
        local missing, canMake = {}, true
        for _, need in ipairs(needs) do
            local held = have[need.id] or 0
            if held < need.amount then
                canMake = false
                missing[#missing + 1] = need.label
            end
            need.have = held
        end
        return {
            id = id, label = label, image = image,
            optimalPower = power, optimalTime = time,
            needs = needs,
            makes = makesId and (Config.GetItemLabel(makesId) or makesId) or nil,
            makesImage = makesId and Config.ItemMap[makesId] and Config.ItemMap[makesId].image or nil,
            canMake = canMake, missing = missing,
            isCustom = isCustom or false
        }
    end

    local catalogue = {}
    for inputItem, r in pairs(Config.MicrowaveRecipes or {}) do
        local def = Config.ItemMap[inputItem]
        catalogue[#catalogue + 1] = entry(
            inputItem,
            Config.GetItemLabel(inputItem) or inputItem,
            def and def.image,
            r.optimalPower, r.optimalTime,
            { { id = inputItem, label = Config.GetItemLabel(inputItem) or inputItem, amount = 1 } },
            r.cookedItem, false
        )
    end
    for _, recipe in ipairs(recipes) do
        local needs = {}
        for _, ing in ipairs(recipe.ingredients or {}) do
            local iid = ing.item and ing.item.id or ing.id
            if iid then
                needs[#needs + 1] = { id = iid, label = Config.GetItemLabel(iid) or iid, amount = ing.amount or 1 }
            end
        end
        local out = recipe.outputItem or recipe.id
        catalogue[#catalogue + 1] = entry(
            recipe.id, recipe.label or out, Config.ItemMap[out] and Config.ItemMap[out].image,
            900, recipe.cookTime or 15, needs, out, true
        )
    end

    table.sort(catalogue, function(a, b)
        if a.canMake ~= b.canMake then return a.canMake end
        return tostring(a.label) < tostring(b.label)
    end)

    cb({
        station = station or { broken = false, cooking = nil, loadedItem = nil, loadedRecipe = nil },
        inventory = invItems,
        recipes = recipes,
        catalogue = catalogue
    })
end)

RegisterNUICallback("startMicrowaveCook", function(data, cb)
    local restId = tonumber(data.restId) or data.restId
    local stationId = tonumber(data.stationId) or data.stationId
    local time = tonumber(data.time) or 0
    local power = tonumber(data.power) or 0
    
    TriggerServerEvent("aty_restaurant:server:StartMicrowaveCook", restId, stationId, time, power)
    cb("ok")
end)

RegisterNUICallback("cancelMicrowaveCook", function(data, cb)
    local restId = tonumber(data.restId) or data.restId
    local stationId = tonumber(data.stationId) or data.stationId
    
    TriggerServerEvent("aty_restaurant:server:CancelMicrowaveCook", restId, stationId)
    cb("ok")
end)

RegisterNUICallback("takeMicrowaveFood", function(data, cb)
    local restId = tonumber(data.restId) or data.restId
    local stationId = tonumber(data.stationId) or data.stationId
    
    TriggerServerEvent("aty_restaurant:server:TakeMicrowaveFood", restId, stationId)
    cb("ok")
end)

RegisterNUICallback("loadMicrowaveIngredients", function(data, cb)
    local restId = tonumber(data.restId) or data.restId
    local stationId = tonumber(data.stationId) or data.stationId
    -- The panel sends `recipeId` for custom menu recipes and `itemName` for the built-in
    -- ones; reading only `recipeName` meant every custom Microwave recipe arrived as nil
    -- and fell through to the "single item" path ("you do not have this item").
    local recipeName = data.recipeName or data.recipeId or data.itemName
    local isCustom = data.isCustom
    if isCustom == nil then isCustom = (data.recipeId ~= nil) end

    TriggerServerEvent("aty_restaurant:server:LoadMicrowaveIngredients", restId, stationId, recipeName, isCustom)
    cb("ok")
end)

RegisterNUICallback("repairMicrowave", function(data, cb)
    local restId = tonumber(data.restId) or data.restId
    local stationId = tonumber(data.stationId) or data.stationId
    
    TriggerServerEvent("aty_restaurant:server:RepairMicrowave", restId, stationId)
    cb("ok")
end)


RegisterNUICallback('paySealFine', function(data, cb)
    local res = SafeCallback('paySealFine', data)
    cb(res)
end)

RegisterNUICallback('transferSealed', function(data, cb)
    local res = SafeCallback('transferSealed', data)
    cb(res)
end)

RegisterNUICallback('launchFromLaptop', function(data, cb)
    TriggerServerEvent('aty_restaurant:server:LaptopLaunchManagement')
    cb('ok')
end)

RegisterNUICallback('requestLaptopData', function(data, cb)
    -- When the management panel is opened inside the gfx-laptop iframe it requests
    -- restaurant data directly rather than going through the standard full-screen flow.
    TriggerServerEvent('aty_restaurant:server:LaptopLaunchManagement')
    cb('ok')
end)

-- Receives restaurant data from server when management panel is opened inside gfx-laptop iframe.
-- Sends data to the Vue app without toggling NUI focus (the laptop OS controls focus).
RegisterNetEvent("aty_restaurant:client:LaptopSendData", function(restId, restaurantData)
    SendNUIMessage({
        action = "setLocales",
        locales = Locales
    })
    SendNUIMessage({
        action = "openManagement",
        restaurantData = restaurantData or { cash = 0, hygiene = 100, reputation = 50, id = restId }
    })
end)


RegisterNUICallback("depositFunds", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("depositFunds", data)
        cb(result or { success = false, message = _t('ui_open_unknown_error') })
    end)
end)

RegisterNUICallback("withdrawFunds", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("withdrawFunds", data)
        cb(result or { success = false, message = _t('ui_open_unknown_error') })
    end)
end)

RegisterNUICallback("getRecipePresets", function(data, cb)
    Citizen.CreateThread(function()
        cb(Config.RecipePresets or {})
    end)
end)

RegisterNUICallback("applyRecipePreset", function(data, cb)
    Citizen.CreateThread(function()
        local result = SafeCallback("applyRecipePreset", data)
        cb(result or false)
    end)
end)


-- ============================================================================
-- INVENTORY "USE ITEM" ENTRY POINT
-- ============================================================================

--- Is this item drunk rather than eaten? Same rule the consume animation uses: the
--- explicit drinks list first, then the menu categories custom recipes carry.
function ATY_IsDrinkItem(itemName, category)
    local cat = string.lower(category or "")
    if cat == "drink" or cat == "drinks" or cat == "coffees" then return true end

    for _, n in ipairs((Config and Config.ConsumeAnims and Config.ConsumeAnims.drinks) or {}) do
        if n == itemName then return true end
    end
    return false
end

--- Called by ox_inventory when a player uses one of this script's food or drink items,
--- through `client.export = 'aty_restaurant.useItem'` in its item definition.
---
--- ox_inventory does not honour qb-core's CreateUseableItem, so on a qb-core server
--- running ox_inventory the framework registration this script also does never fires:
--- using food did nothing at all, with no error to explain it. This export is the path
--- ox_inventory actually calls.
---
--- ox_inventory removes the item itself (`consume`, default 1) and runs its own progress
--- bar from `client.usetime`, so nothing here removes anything — doing so would take two.
function ATY_UseInventoryItem(data, slot)
    local itemName = data and (data.name or data.item)
    if not itemName then return end

    -- ox_inventory returns the moment it sees an item has client.export: it does NOT
    -- run its own useItem, so nothing consumes the item unless the export asks for it.
    -- Without this call the food was eaten and stayed in the inventory.
    --
    -- The third argument (noAnim) makes ox skip its own progress bar and consume the
    -- item at once; the eating animation is then this script's, played in the callback.
    -- Letting ox animate depended on the inventory honouring client.anim/client.prop,
    -- and forks in the field (a customer on "prism") do not — they consumed the item and
    -- showed nothing. Our own animation works on every inventory that can consume.
    if GetResourceState("ox_inventory") ~= "started" then return end

    exports.ox_inventory:useItem(data, function(result)
        -- nil/false means cancelled, out of reach, or already gone. Playing the eating
        -- animation and filling hunger for an item the inventory refused to take would
        -- be a free meal.
        if not result then return end

        local def = Config and Config.ItemMap and Config.ItemMap[itemName]
        -- ConsumeItem plays the animation and prop, then fills hunger/thirst itself.
        TriggerEvent("aty_restaurant:client:ConsumeItem",
            itemName,
            (def and def.category) or "food",
            (def and def.consumeTime) or 5000)
    end, true)
end

exports('useItem', ATY_UseInventoryItem)
