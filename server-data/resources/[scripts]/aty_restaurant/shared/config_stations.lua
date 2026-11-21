-- Defensive: these files only extend Config, they never own it. If anything earlier in
-- the shared bundle fails to load, this keeps the failure pointing at the real cause
-- instead of raising "attempt to index a nil value (global 'Config')" here.
Config = Config or {}

-- ==========================================
-- Stations & Upgrades Configuration
-- ==========================================

Config.StationTypes = {
    -- prop_cooker_03 is a full kitchen cooker; v_res_ovenhobmod is only the hob module,
    -- which reads as a bare countertop cutout rather than a stove.
    ['grill'] = { label = 'Grill', icon = 'ph ph-fire', model = 'prop_cooker_03', maxSlots = 4 },
    ['fryer'] = { label = 'Fryer', icon = 'ph ph-thermometer-hot', model = 'prop_chip_fryer', maxSlots = 2 },
    ['prep_board'] = { label = 'Prep / Assembly Board', icon = 'ph ph-knife', model = 'v_res_mchopboard' },
    ['sink'] = { label = 'Sink', icon = 'ph ph-drop', model = 'prop_sink_02' },
    ['management_pc'] = { label = 'Management PC', icon = 'ph ph-laptop', model = 'aty_tablet' },
    ['pos'] = { label = 'Point of Sale (POS)', icon = 'ph ph-receipt', model = 'prop_till_01' },
    ['delivery_tray'] = { label = 'Delivery Tray', icon = 'ph ph-tray', model = 'aty_food_tray' },
    ['todo'] = { label = 'Order List (TODO)', icon = 'ph ph-list-checks', model = 'aty_tablet' },
    
    ['dui_kiosk'] = { label = 'Self-Service Kiosk (DUI)', icon = 'ph ph-device-tablet' },
    ['dui_menu'] = { label = 'Menu Display (DUI)', icon = 'ph ph-list-dashes' },
    ['dui_orderboard'] = { label = 'Order Board (DUI)', icon = 'ph ph-clipboard-text' },

    ['purchase_point'] = { label = 'Purchase Point', icon = 'ph ph-file-text', model = 'aty_notepad' },
    ['beverage_dispenser'] = { label = 'Beverage Dispenser', icon = 'ph ph-brandy', model = 'prop_juice_dispenser', maxSlots = 1 },
    ['coffee_machine'] = { label = 'Coffee Machine', icon = 'ph ph-coffee', model = 'aty_coffee_machine' },
    ['espresso'] = { label = 'Espresso Machine', icon = 'ph ph-coffee', model = 'aty_coffee_machine' },
    ['microwave'] = { label = 'Microwave', icon = 'ph ph-waves', model = 'aty_microwave' },
    ['fridge'] = { label = 'Fridge', icon = 'ph ph-snowflake', model = 'prop_fridge_01' },
    -- aty_pizza_oven: double-deck stone oven on a stand (aty_restaurant_assets). The game's own
    -- 2 m brick oven is 'prop_pizza_oven_01'.
    ['pizza_oven'] = { label = 'Pizza Oven', icon = 'ph ph-oven', model = 'aty_pizza_oven', maxSlots = 2 },
    ['trash_bin'] = { label = 'Trash Bin', icon = 'ph ph-trash', model = 'prop_bin_07d' },
    ['mop_bucket'] = { label = 'Mop Bucket', icon = 'ph ph-bucket', model = 'aty_mob_bucket', zOffset = 0.2 },
    
    ['cleaning_station'] = { label = 'Cleaning Bucket', icon = 'ph ph-broom', model = 'aty_mob_bucket' },
    ['condiment_set'] = { label = 'Condiment Set', icon = 'ph ph-drop', model = 'h4_prop_h4_saltshaker_01a', zOffset = 0.0 },
    ['tray_prop'] = { label = 'Empty Tray Prop', icon = 'ph ph-tray', model = 'aty_food_tray' },
    ['seat'] = { label = 'Customer Seat', icon = 'ph-fill ph-chair', model = 'prop_chair_01b' },

    -- Clock-In / Clock-Out Terminal
    -- Employees interact with this prop to start/end their shift.
    -- Change `model` to any prop you prefer (e.g. 'prop_ld_keypad_01', a wall keypad).
    ['clock_terminal'] = { label = 'Clock-In Terminal', icon = 'ph ph-clock-countdown', model = 'ch_prop_fingerprint_scanner_01a' },

}

-- The props a grill station can be placed as, offered in the admin menu when a grill is
-- spawned. The first entry is what grills have always been; stations placed before this
-- existed carry no choice and keep it. `pan` says whether the grill pan (Config.GrillPan)
-- belongs on that prop: a pan on a flat griddle or a BBQ rack looks wrong, so it is off
-- there. Add your own prop here; only models listed here can be chosen.
Config.GrillModels = {
    { model = 'prop_cooker_03',   label = 'Kitchen cooker',    pan = true  },
    { model = 'prop_griddle_01',  label = 'Flat-top griddle',  pan = false },
    { model = 'prop_griddle_02',  label = 'Large griddle',     pan = false },
    { model = 'prop_bbq_1',       label = 'BBQ grill',         pan = false },
    { model = 'prop_bbq_4',       label = 'Large BBQ grill',   pan = false },
    { model = 'prop_kebab_grill', label = 'Kebab grill',       pan = false },
}

local function GrillModelEntry(model)
    if type(model) ~= 'string' then return nil end
    for _, g in ipairs(Config.GrillModels or {}) do
        if g.model == model then return g end
    end
    return nil
end

--- The prop a placed station is drawn with: the grill's chosen model when it is one of the
--- listed ones, otherwise the station type's own. `coords` is the station's coords table.
function Config.StationModel(stype, coords)
    local def = Config.StationTypes and Config.StationTypes[stype]
    local default = def and def.model
    if stype == 'grill' and type(coords) == 'table' and GrillModelEntry(coords.model) then
        return coords.model
    end
    return default
end

--- Does the grill pan belong on this grill? (A grill with no choice stored is the cooker.)
function Config.GrillAllowsPan(coords)
    local entry = GrillModelEntry(type(coords) == 'table' and coords.model or nil)
        or GrillModelEntry(Config.StationTypes and Config.StationTypes.grill and Config.StationTypes.grill.model)
    if not entry then return true end
    return entry.pan ~= false
end

--- How many items a cooking station holds at once. The grill is placed with four slots
--- (maxSlots), but the take, clean and add options and the server all stopped at two, so the
--- last two slots could be placed and never used. Never fewer than two, as before.
function Config.StationSlots(stype)
    local def = Config.StationTypes and Config.StationTypes[stype]
    return math.max((def and def.maxSlots) or 2, 2)
end

Config.DispenserUpgrades = {
    [1] = { maxWater = 100, maxSyrup = 50,  price = 0, maxSlots = 1 },
    [2] = { maxWater = 200, maxSyrup = 100, price = 10000, maxSlots = 2 },
    [3] = { maxWater = 400, maxSyrup = 200, price = 25000, maxSlots = 3 },
    [4] = { maxWater = 800, maxSyrup = 400, price = 50000, maxSlots = 4 }
}

-- Station display name. Falls back to the config label (and then the raw type) so a
-- station type added by a server owner still shows something sensible.
function Config.GetStationLabel(stype)
    if not stype then return "" end
    local key = "station_" .. stype
    if Locales and Locales[key] then return Locales[key] end
    local def = Config.StationTypes and Config.StationTypes[stype]
    return (def and def.label) or stype
end
