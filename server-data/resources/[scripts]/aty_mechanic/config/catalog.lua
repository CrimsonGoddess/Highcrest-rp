Config.Tabs = {
    { id = 'cos',  labelKey = 'tab_cos',  goalKey = 'goal_cos'  },
    { id = 'perf', labelKey = 'tab_perf', goalKey = 'goal_perf' },
    { id = 'pro',  labelKey = 'tab_pro',  goalKey = 'goal_pro'  },
}
Config.DefaultTab = 'cos'

-- The menu's home screen: one tile per group (Config.Sections) and one per tab without groups,
-- in `order` (section or tab ids; any left out follow in config order). `popular`: the quick
-- picks the search shows before anything is typed (category ids; missing ones are skipped).
Config.Home = {
    order   = { 'paint', 'wheels', 'perf', 'body', 'lights', 'interior', 'plates', 'pro', 'other' },
    popular = { 'paint1', 'wheels', 'neon', 'tint', 'engine', 'induction', 'susp', 'xenon', 'livery', 'horn' },
}

--[[
    Category types: 'package' | 'paint' | 'mod' | 'toggle' | 'wheels' | 'option' | 'light' | 'extra' | 'tune' | 'chameleon'
    'mod' with `field`: a numbered list stored in that build field instead of build.mods (modType is
    then only the key of its count in the vehicle scan). 'option': fixed options, the chosen one's
    `index` written to the build field `field`. Options with `stock = true` remove the part (no item
    needed to install them; see Catalog.IsStock).
    Price fields (whole dollars): fixed, perLevel, prices (index -> price), percent (of the vehicle value),
    sale (percent off), saleByIndex. stats are display only. locks = { [index] = level }.
    'mod' categories only show up when the vehicle actually has options for that mod type.
]]
-- Light options. Neon / smoke colours are the game's own presets; xenon colours are its index list.
do
    local palette = {
        { 'white', 222, 222, 255 }, { 'blue', 2, 21, 255 }, { 'eblue', 3, 83, 255 }, { 'mint', 0, 255, 140 },
        { 'lime', 94, 255, 1 }, { 'yellow', 255, 255, 0 }, { 'gold', 255, 150, 5 }, { 'orange', 255, 62, 0 },
        { 'red', 255, 1, 1 }, { 'ponypink', 255, 50, 100 }, { 'hotpink', 255, 5, 190 }, { 'purple', 35, 1, 255 },
        { 'blacklight', 15, 3, 255 },
    }
    local function hex(r, g, b) return ('#%02x%02x%02x'):format(r, g, b) end
    local xenon = {
        { id = 'off', labelKey = 'opt_off', price = 0, stock = true, set = { xenon = false } },
        { id = 'stock', labelKey = 'lc_stock', price = 900, swatch = '#eef3ff', set = { xenon = true, xenonColor = -1 } },
    }
    local neonColor, smoke = {}, { { id = 'off', labelKey = 'opt_off', price = 0, stock = true, set = { smoke = false } } }
    for i, c in ipairs(palette) do
        local id, r, g, b = c[1], c[2], c[3], c[4]
        xenon[#xenon + 1] = { id = id, labelKey = 'lc_' .. id, price = 1250, swatch = hex(r, g, b), set = { xenon = true, xenonColor = i - 1 } }
        neonColor[#neonColor + 1] = { id = id, labelKey = 'lc_' .. id, price = 350, swatch = hex(r, g, b), set = { neonColor = { r, g, b } } }
        smoke[#smoke + 1] = { id = id, labelKey = 'lc_' .. id, price = 600, swatch = hex(r, g, b), set = { smoke = true, smokeColor = { r, g, b } } }
    end
    smoke[#smoke + 1] = { id = 'black', labelKey = 'lc_black', price = 600, swatch = '#111111', set = { smoke = true, smokeColor = { 1, 1, 1 } } }
    -- neon sides in the game's order: left, right, front, back
    local neon = {
        { id = 'off',   labelKey = 'opt_off',      price = 0,    stock = true, set = { neon = { false, false, false, false } } },
        { id = 'front', labelKey = 'neon_front',   price = 900,  set = { neon = { false, false, true, false } } },
        { id = 'rear',  labelKey = 'neon_rear',    price = 900,  set = { neon = { false, false, false, true } } },
        { id = 'sides', labelKey = 'neon_sides',   price = 1500, set = { neon = { true, true, false, false } } },
        { id = 'fb',    labelKey = 'neon_fb',      price = 1600, set = { neon = { false, false, true, true } } },
        { id = 'all',   labelKey = 'neon_all',     price = 2800, set = { neon = { true, true, true, true } } },
    }
    Config.LightOptions = { xenon = xenon, neon = neon, neonColor = neonColor, smoke = smoke }
end

Config.Categories = {
    { id = 'kits',   tab = 'pro', type = 'package', group = 'kits',   descKey = 'desc_kits' },
    { id = 'stages', tab = 'pro', type = 'package', group = 'stages', descKey = 'desc_stages' },

    { id = 'paint1', tab = 'cos', type = 'paint', channel = 'primary',   descKey = 'desc_paint1' },
    { id = 'paint2', tab = 'cos', type = 'paint', channel = 'secondary', descKey = 'desc_paint2' },
    { id = 'pearl',  tab = 'cos', type = 'paint', channel = 'pearl', isNew = true, descKey = 'desc_pearl' },
    { id = 'chameleon', tab = 'cos', type = 'chameleon', isNew = true, descKey = 'desc_chameleon' },
    { id = 'wheelcol', tab = 'cos', type = 'paint', channel = 'wheel',     descKey = 'desc_wheelcol' },
    { id = 'intcol',   tab = 'cos', type = 'paint', channel = 'interior',  descKey = 'desc_intcol' },
    { id = 'dashcol',  tab = 'cos', type = 'paint', channel = 'dashboard', descKey = 'desc_dashcol' },
    { id = 'wheels', tab = 'cos', type = 'wheels', fixed = 1400, perLevel = 8, percent = 0.004, descKey = 'desc_wheels' },
    { id = 'spoiler', tab = 'cos', type = 'mod', modType = 0, prices = { [0] = 600, [1] = 1450, [2] = 2100 }, fixed = 600, perLevel = 350, percent = 0.002,
      stats = { [1] = { hdl = 0.2 }, [2] = { hdl = 0.3 } }, descKey = 'desc_spoiler' },
    { id = 'fbumper', tab = 'cos', type = 'mod', modType = 1,  fixed = 500, perLevel = 150, percent = 0.0015, descKey = 'desc_body' },
    { id = 'rbumper', tab = 'cos', type = 'mod', modType = 2,  fixed = 500, perLevel = 150, percent = 0.0015, descKey = 'desc_body' },
    { id = 'skirts',  tab = 'cos', type = 'mod', modType = 3,  fixed = 450, perLevel = 120, percent = 0.0012, descKey = 'desc_body' },
    { id = 'exhaust', tab = 'cos', type = 'mod', modType = 4,  prices = { [0] = 500, [1] = 1100, [2] = 1500 }, fixed = 500, perLevel = 300, descKey = 'desc_exhaust' },
    { id = 'frame',   tab = 'cos', type = 'mod', modType = 5,  fixed = 700, perLevel = 200, descKey = 'desc_body' },
    { id = 'grille',  tab = 'cos', type = 'mod', modType = 6,  fixed = 350, perLevel = 100, descKey = 'desc_body' },
    { id = 'hood',    tab = 'cos', type = 'mod', modType = 7,  fixed = 600, perLevel = 150, descKey = 'desc_body' },
    { id = 'fender',  tab = 'cos', type = 'mod', modType = 8,  fixed = 400, perLevel = 100, descKey = 'desc_body' },
    { id = 'rfender', tab = 'cos', type = 'mod', modType = 9,  fixed = 400, perLevel = 100, descKey = 'desc_body' },
    { id = 'roof',    tab = 'cos', type = 'mod', modType = 10, fixed = 500, perLevel = 150, descKey = 'desc_body' },
    { id = 'tint',    tab = 'cos', type = 'option', field = 'windowTint', options = {
        { id = '0', index = 0, stock = true, labelKey = 'tint_none',  price = 0 },
        { id = '3', index = 3, labelKey = 'tint_light', price = 150 },
        { id = '2', index = 2, labelKey = 'tint_dark',  price = 250 },
        { id = '5', index = 5, labelKey = 'tint_limo',  price = 400 },
      }, descKey = 'desc_tint' }, -- window tint index meanings: verify in game
    { id = 'plate',   tab = 'cos', type = 'option', field = 'plateIndex', options = {
        { id = '0', index = 0, labelKey = 'plate_0', price = 0 },
        { id = '3', index = 3, labelKey = 'plate_3', price = 150 },
        { id = '4', index = 4, labelKey = 'plate_4', price = 150 },
        { id = '1', index = 1, labelKey = 'plate_1', price = 250 },
        { id = '2', index = 2, labelKey = 'plate_2', price = 250 },
        { id = '5', index = 5, labelKey = 'plate_5', price = 400 },
      }, descKey = 'desc_plate' },
    -- the plate's text: typed in the menu, settled when the car leaves the menu (server/plates.lua)
    { id = 'platetext', tab = 'cos', type = 'platetext', field = 'plateText', isNew = true, price = 6500, descKey = 'desc_platetext' },
    -- liveries: mod 48 on tuned cars, the model's own liveries (SetVehicleLivery) on the rest
    { id = 'livery',  tab = 'cos', type = 'mod', modType = 48, fixed = 900, perLevel = 120, percent = 0.001, descKey = 'desc_livery' },
    { id = 'roofliv', tab = 'cos', type = 'mod', modType = 'roofLivery', field = 'roofLivery', fixed = 700, perLevel = 100, descKey = 'desc_roofliv' },
    { id = 'horn',    tab = 'cos', type = 'mod', modType = 14, fixed = 350, perLevel = 60, descKey = 'desc_horn' },

    -- lights: options carry `set`, the part of build.lights they write (see shared/schema.lua)
    { id = 'xenon', tab = 'cos', type = 'light', descKey = 'desc_xenon', options = Config.LightOptions.xenon },
    -- neoncolor is its own category for prices / carts / installs, but the menu shows it inside Neon
    { id = 'neon', tab = 'cos', type = 'light', descKey = 'desc_neon', subLabelKey = 'neon_layout', options = Config.LightOptions.neon },
    { id = 'neoncolor', tab = 'cos', type = 'light', descKey = 'desc_neoncolor', parent = 'neon', subLabelKey = 'neon_color', options = Config.LightOptions.neonColor },
    { id = 'smoke', tab = 'cos', type = 'light', descKey = 'desc_smoke', options = Config.LightOptions.smoke },

    { id = 'engine', tab = 'perf', type = 'mod', modType = 11, prices = { [0] = 1800, [1] = 3400, [2] = 5200, [3] = 7500 },
      stats = { [0] = { spd = 0.3, acc = 0.4 }, [1] = { spd = 0.6, acc = 0.8 }, [2] = { spd = 0.9, acc = 1.2 }, [3] = { spd = 1.2, acc = 1.6 } },
      locks = { [3] = 3 }, maxIndex = 3, descKey = 'desc_engine' },
    { id = 'induction', tab = 'perf', type = 'toggle', modType = 18, price = 4500, stats = { on = { spd = 0.4, acc = 1.0 } }, descKey = 'desc_induction' },
    { id = 'trans',  tab = 'perf', type = 'mod', modType = 13, prices = { [0] = 1200, [1] = 2400, [2] = 3800 },
      stats = { [0] = { acc = 0.3 }, [1] = { spd = 0.1, acc = 0.6 }, [2] = { spd = 0.2, acc = 0.9 } }, maxIndex = 2, descKey = 'desc_trans' },
    { id = 'brakes', tab = 'perf', type = 'mod', modType = 12, prices = { [0] = 900, [1] = 1800, [2] = 2900 },
      stats = { [0] = { hdl = 0.2 }, [1] = { hdl = 0.4 }, [2] = { hdl = 0.7 } }, maxIndex = 2, descKey = 'desc_brakes' },
    { id = 'susp',   tab = 'perf', type = 'mod', modType = 15, prices = { [0] = 1000, [1] = 1900, [2] = 3100, [3] = 4200 },
      stats = { [0] = { hdl = 0.3, off = -0.3 }, [1] = { hdl = 0.5, off = -0.5 }, [2] = { hdl = 0.8, off = -0.9 }, [3] = { hdl = 1.0, off = -1.1 } }, maxIndex = 3, descKey = 'desc_susp' },
    { id = 'armor',  tab = 'perf', type = 'mod', modType = 16, options = {
        { id = '0', index = 0, labelKey = 'armor_20',  price = 2500, stats = { str = 0.8 } },
        { id = '2', index = 2, labelKey = 'armor_60',  price = 6000, stats = { str = 2.4 } },
        { id = '4', index = 4, labelKey = 'armor_100', price = 9500, stats = { str = 4.0 } },
      }, maxIndex = 4, descKey = 'desc_armor' },
    -- our own parts: fixed options written to a build field (effects: client/nitro.lua)
    -- tyres / rim fit / stance (effects: client/stance.lua)
    { id = 'tyres', tab = 'cos', type = 'option', field = 'tyres', descKey = 'desc_tyres', options = {
        { id = '0', index = 0, stock = true, labelKey = 'tyres_0', price = 0 },
        { id = '1', index = 1, labelKey = 'tyres_1', price = 600 },
        { id = '2', index = 2, labelKey = 'tyres_2', price = 1800, stats = { hdl = -1.0 } },
      } },
    -- 'tune': values set one by one in the menu (sliders), stored in a build field; option 'stock'
    -- removes them, option 'tuned' carries the values. price = for any tuned setup.
    { id = 'wheelfit', tab = 'cos', type = 'tune', field = 'wheelFit', price = 1200, descKey = 'desc_wheelfit', params = {
        { key = 'w', labelKey = 'tune_w', min = -20, max = 80, step = 1, unit = '%' },
        { key = 's', labelKey = 'tune_s', min = -10, max = 25, step = 1, unit = '%' },
      } },
    { id = 'stance', tab = 'cos', type = 'tune', field = 'stance', price = 2500, isNew = true, descKey = 'desc_stance', params = {
        { key = 'cf', labelKey = 'tune_cf', min = -15, max = 5, step = 0.1, unit = '°' },
        { key = 'cr', labelKey = 'tune_cr', min = -15, max = 5, step = 0.1, unit = '°' },
        { key = 'tf', labelKey = 'tune_tf', min = -30, max = 120, step = 1, unit = 'mm' },
        { key = 'tr', labelKey = 'tune_tr', min = -30, max = 120, step = 1, unit = 'mm' },
        { key = 'h',  labelKey = 'tune_h',  min = -40, max = 120, step = 1, unit = 'mm' },
      } },
    -- ECU map (shared/ecu.lua): power against stress. `fx` per unit of a value, { below zero, above zero }.
    { id = 'ecu', tab = 'perf', type = 'tune', field = 'ecu', price = 4500, isNew = true, descKey = 'desc_ecu', params = {
        { key = 'b', labelKey = 'tune_ecu_b', min = 0,  max = 25, step = 1,   unit = '%', fx = { power = { 0, 0.008 },       stress = { 0, 0.018 } } },
        { key = 't', labelKey = 'tune_ecu_t', min = -4, max = 6,  step = 0.5, unit = '°', fx = { power = { 0.01, 0.01 },     stress = { 0.025, 0.058 } } },
        { key = 'f', labelKey = 'tune_ecu_f', min = -10, max = 10, step = 1,  unit = '%', fx = { power = { -0.004, -0.004 }, stress = { -0.03, -0.025 } } },
      } },
    { id = 'enginesound', tab = 'perf', type = 'option', field = 'engineSound', isNew = true, descKey = 'desc_enginesound', options = (function()
        local o = { { id = '0', index = 0, stock = true, labelKey = 'opt_stock', price = 0 } }
        for i, name in ipairs(Config.EngineSounds or {}) do o[#o + 1] = { id = tostring(i), index = i, model = name, price = 2200 } end
        return o
      end)() },
    { id = 'antilag', tab = 'perf', type = 'option', field = 'antilag', descKey = 'desc_antilag', options = {
        { id = '0', index = 0, stock = true, labelKey = 'opt_off', price = 0 },
        { id = '1', index = 1, labelKey = 'opt_on_plain', price = 3500 },
      } },
    { id = 'handling', tab = 'perf', type = 'option', field = 'handling', descKey = 'desc_handling', options = {
        { id = '0', index = 0, stock = true, labelKey = 'opt_stock', price = 0 },
        { id = '1', index = 1, labelKey = 'hdl_grip', price = 4000, stats = { hdl = 0.6 } },
        { id = '2', index = 2, labelKey = 'hdl_drift', price = 4000, stats = { hdl = -0.8 } },
      } },
    { id = 'launch', tab = 'perf', type = 'option', field = 'launch', isNew = true, descKey = 'desc_launch', options = {
        { id = '0', index = 0, stock = true, labelKey = 'opt_off', price = 0 },
        { id = '1', index = 1, labelKey = 'opt_on_plain', price = 3800, stats = { acc = 0.3 } },
      } },
    { id = 'gearbox', tab = 'perf', type = 'option', field = 'gearbox', isNew = true, descKey = 'desc_gearbox', options = {
        { id = '0', index = 0, stock = true, labelKey = 'gear_opt_auto', price = 0 },
        { id = '1', index = 1, labelKey = 'gear_opt_manual', price = 4800 },
      } },
    { id = 'airsusp', tab = 'perf', type = 'option', field = 'airsusp', isNew = true, descKey = 'desc_airsusp', options = {
        { id = '0', index = 0, stock = true, labelKey = 'opt_off', price = 0 },
        { id = '1', index = 1, labelKey = 'opt_on_plain', price = 6500 },
      } },
    { id = 'intake', tab = 'perf', type = 'option', field = 'intake', descKey = 'desc_intake', options = {
        { id = '0', index = 0, stock = true, labelKey = 'opt_stock', price = 0 },
        { id = '1', index = 1, labelKey = 'intake_1', price = 1800, stats = { acc = 0.2 } },
        { id = '2', index = 2, labelKey = 'intake_2', price = 3200, stats = { acc = 0.4 } },
        { id = '3', index = 3, labelKey = 'intake_3', price = 4800, stats = { acc = 0.6 } },
      } },
    { id = 'nitro', tab = 'perf', type = 'option', field = 'nitro', isNew = true, descKey = 'desc_nitro', options = {
        { id = '0', index = 0, stock = true, labelKey = 'opt_off', price = 0 },
        { id = '1', index = 1, labelKey = 'nitro_1', price = 3500, stats = { acc = 0.6 } },
        { id = '2', index = 2, labelKey = 'nitro_2', price = 6500, stats = { acc = 0.9 } },
        { id = '3', index = 3, labelKey = 'nitro_3', price = 14500, stats = { acc = 1.3 }, illegal = true },   -- underground only
      } },
    -- unlocked ECU (underground only): the ECU map's power gain and stress times `fx` (shared/ecu.lua)
    { id = 'ecuchip', tab = 'perf', type = 'option', field = 'ecuUnlock', illegal = true, descKey = 'desc_ecuchip', fx = { power = 1.5, stress = 1.4 }, options = {
        { id = '0', index = 0, stock = true, labelKey = 'opt_off', price = 0 },
        { id = '1', index = 1, labelKey = 'opt_on_plain', price = 9500, stats = { acc = 0.4 } },
      } },
}

-- Benny's / interior mod types 25..46, appended with one price rule each.
do
    local bennys = {
        { 'plateholder', 25 }, { 'vanity', 26 }, { 'trima', 27 }, { 'ornaments', 28 }, { 'dashboard', 29 },
        { 'dial', 30 }, { 'doorspeaker', 31 }, { 'seats', 32 }, { 'steering', 33 }, { 'shifter', 34 },
        { 'aplate', 35 }, { 'speakers', 36 }, { 'trunk', 37 }, { 'hydraulics', 38 }, { 'engineblock', 39 },
        { 'airfilter', 40 }, { 'struts', 41 }, { 'archcover', 42 }, { 'aerials', 43 }, { 'trimb', 44 },
        { 'tank', 45 }, { 'windows', 46 },
    }
    for _, b in ipairs(bennys) do
        Config.Categories[#Config.Categories + 1] = {
            id = b[1], tab = 'cos', type = 'mod', modType = b[2], fixed = 300, perLevel = 90, percent = 0.001, descKey = 'desc_body',
        }
    end
end

-- Vehicle extras 0..12 (roof bars, lights, guards... whatever the model has). Each is its own
-- category (prices, carts, installs) with on / off; the menu shows the ones the car has under
-- one "Extras" entry. `price` is for turning one on; turning it off is free.
for id = 0, 12 do
    Config.Categories[#Config.Categories + 1] = { id = 'extra' .. id, tab = 'cos', type = 'extra', extraId = id, price = 250, group = 'extras' }
end

-- Menu groups. A tab listed here opens on its groups; a group opens on its categories. Categories
-- of the tab that no group names land in the group marked `rest`.
Config.Sections = {
    cos = {
        { id = 'paint',    cats = { 'paint1', 'paint2', 'pearl', 'chameleon', 'wheelcol', 'intcol', 'dashcol', 'livery', 'roofliv' } },
        { id = 'body',     cats = { 'spoiler', 'fbumper', 'rbumper', 'skirts', 'hood', 'fender', 'rfender', 'roof', 'grille', 'frame', 'exhaust',
                                    'archcover', 'aerials', 'trima', 'trimb', 'tank', 'windows', 'tint' } },
        { id = 'wheels',   cats = { 'wheels', 'tyres', 'wheelfit', 'stance', 'smoke', 'hydraulics' } },
        { id = 'lights',   cats = { 'xenon', 'neon' } },
        { id = 'interior', cats = { 'seats', 'steering', 'shifter', 'dashboard', 'dial', 'doorspeaker', 'ornaments', 'speakers' } },
        { id = 'plates',   cats = { 'plate', 'platetext', 'plateholder', 'vanity', 'aplate' } },
        { id = 'other',    cats = { 'horn', 'extras', 'trunk', 'engineblock', 'airfilter', 'struts' }, rest = true },
    },
}

Config.PerformanceCaps = { [11] = 3, [12] = 2, [13] = 2, [15] = 3, [16] = 4 }
Config.Limits = { maxCosmeticIndex = 120, maxWheelType = 12, maxWheelIndex = 250 }

-- Wheel type index -> locale key (index meanings: verify in game)
Config.WheelTypes = {
    [0] = 'wheel_sport', [1] = 'wheel_muscle', [2] = 'wheel_lowrider', [3] = 'wheel_suv', [4] = 'wheel_offroad',
    [5] = 'wheel_tuner', [6] = 'wheel_bike', [7] = 'wheel_highend', [8] = 'wheel_bennys_original', [9] = 'wheel_bennys_bespoke',
    [10] = 'wheel_open', [11] = 'wheel_street', [12] = 'wheel_track',
}
