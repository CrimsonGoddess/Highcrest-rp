-- Defensive: these files only extend Config, they never own it. If anything earlier in
-- the shared bundle fails to load, this keeps the failure pointing at the real cause
-- instead of raising "attempt to index a nil value (global 'Config')" here.
Config = Config or {}

-- ==========================================
-- Items & Consumables Configuration
-- ==========================================

-- Spoilage Times (in seconds). If an item doesn't have a specific `spoilTime` defined, it will use these category defaults.
Config.SpoilTimes = {
    meat = 300,  -- 5 minutes
    veg = 600,   -- 10 minutes
    dry = nil,   -- Dry goods do not spoil
    general = nil -- Drinks/General do not spoil
}

-- Possible hidden allergies assigned to characters on creation
Config.Allergies = {
    "peanut",
    "gluten",
    "lactose",
    "seafood"
}

-- ─── Kiosk / Menu Categories ──────────────────────────────────────────────────
Config.MenuCategories = {
    { label = 'menu_cat_all', value = 'All' },
    { label = 'menu_cat_mains', value = 'Mains' },
    { label = 'menu_cat_pizzas', value = 'Pizzas' },
    { label = 'menu_cat_sushis', value = 'Sushis' },
    { label = 'menu_cat_snacks', value = 'Snacks' },
    { label = 'menu_cat_desserts', value = 'Desserts' },
    { label = 'menu_cat_drinks', value = 'Drinks' },
    { label = 'menu_cat_coffees', value = 'Coffees' },
}

-- ─── Item Definitions ────────────────────────────────────────────────────────
-- This is the SINGLE SOURCE OF TRUTH for all items used in the restaurant.
--   name          : Internal item name (matches inventory item name)
--   localeKey     : Key in Locales table for display label
--   image         : Image filename in web/public/ (used by NUI)
--   category      : 'meat' | 'veg' | 'dry' | 'general'
--   storageType   : 'freezer' | 'storage'
--   expirySeconds : Time until spoiled in seconds (nil = never spoils)
--   grill         : Can be placed on grill (boolean)
--   fryer         : Can be placed in fryer (boolean)
--   consumeTime   : Tüketim süresi (milisaniye cinsinden). Belirtilmezse varsayılan 5000ms alınır.
Config.Items = {
    -- ── Meats ────────────────────────────────────────────────────────────────
    { name = 'raw_patty', localeKey = 'item_raw_patty', image = 'raw_patty.webp', category = 'meat', grill = true,  fryer = false, cost = 10, weight = 0.5, supplierCategory = 'Meat', icon = 'ph ph-hamburger', cookedItem = 'cooked_patty', propType = 'spatula', models = { cooking = "aty_patty_raw", rare = "aty_patty_rare", medium = "aty_patty_medium", well_done = "aty_patty_welldone", done = "aty_patty_welldone", burnt = "aty_patty_burnt" } },
    { name = 'cooked_patty', localeKey = 'item_cooked_patty', image = 'cooked_patty.webp', category = 'meat', grill = false, fryer = false, cost = 0, icon = 'ph ph-hamburger', propType = 'spatula', consumeTime = 5000, hunger = 20 },

    { name = 'raw_meat',  localeKey = 'item_raw_meat',  image = 'raw_meat.webp',  category = 'meat', grill = true,  fryer = false, cost = 10, weight = 0.5, supplierCategory = 'Meat', icon = 'ph ph-bone', cookedItem = 'cooked_meat', propType = 'spatula', models = { cooking = "aty_steak_raw", done = "aty_steak_done", burnt = "aty_steak_burnt" } },
    { name = 'cooked_meat', localeKey = 'item_cooked_meat', image = 'cooked_meat.webp', category = 'meat', grill = false, fryer = false, cost = 0, icon = 'ph ph-bone', propType = 'spatula', consumeTime = 5000, hunger = 20 },

    { name = 'meat',      localeKey = 'item_meat',      image = 'meat.webp',      category = 'meat', grill = false, fryer = false, cost = 10, weight = 0.5, supplierCategory = 'Meat', icon = 'ph ph-bone' },
    -- ── Veggies ──────────────────────────────────────────────────────────────
    { name = 'raw_potato',localeKey = 'item_potato',image = 'potato.webp',category = 'veg',  grill = false, fryer = true, cost = 3, weight = 0.8, supplierCategory = 'Veggies', icon = 'ph ph-plant', cookedItem = 'fried_potato', propType = 'basket', models = { cooking = "aty_fries_raw", done = "aty_fries_done", burnt = "aty_fries_burnt" },
        fryerModifiers = {
            { item = "salt", result = "frenchfries", label = "French Fries", icon = "ph ph-shaker" },
            { item = "spice", result = "serratedfrenchfries", label = "Serrated Fries", icon = "ph ph-shaker" }
        } 
    },
    { name = 'fried_potato', localeKey = 'item_fried_potato', image = 'fried_potato.webp', category = 'veg', grill = false, fryer = false, cost = 0, icon = 'ph ph-plant', propType = 'basket', consumeTime = 5000 , hunger = 20 },
    
    { 
        name = 'onion_rings', localeKey = 'item_onion_rings', image = 'onion_rings.webp', category = 'veg', grill = false, fryer = true, cost = 3, weight = 0.5, supplierCategory = 'Veggies', icon = 'ph ph-circle', cookedItem = 'cooked_onion_rings', propType = 'basket', models = { cooking = "aty_onion_rings_raw", done = "aty_onion_rings_done", burnt = "aty_onion_rings_done" },
        fryerModifiers = {
            { item = "oil", result = "fried_onion_rings", label = "Fried Onion Rings", icon = "ph ph-drop" }
        }
    },
    { name = 'cooked_onion_rings', localeKey = 'item_cooked_onion_rings', image = 'onion_rings.webp', category = 'veg', grill = false, fryer = false, cost = 0, icon = 'ph ph-circle', propType = 'basket', consumeTime = 5000 , hunger = 18 },
    { name = 'fried_onion_rings', localeKey = 'item_fried_onion_rings', image = 'fried_onion_rings.webp', category = 'veg', grill = false, fryer = false, cost = 0, icon = 'ph ph-circle', propType = 'basket', consumeTime = 5000 , hunger = 18 },
    -- ── Dry Goods / Pantry ───────────────────────────────────────────────────
    { name = 'bread',   localeKey = 'item_bread',   image = 'bread.webp',   category = 'dry', grill = false, fryer = false, cost = 5, weight = 0.1, supplierCategory = 'Pantry', icon = 'ph ph-package' },
    { name = 'lettuce', localeKey = 'item_lettuce', image = 'lettuce.webp', category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.2, supplierCategory = 'Veggies', icon = 'ph ph-leaf' },
    { name = 'tomato',  localeKey = 'item_tomato',  image = 'tomato.webp',  category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.2, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'cheese',  localeKey = 'item_cheese',  image = 'cheese.webp',  category = 'dry', grill = false, fryer = false, cost = 4, weight = 0.2, supplierCategory = 'Pantry', icon = 'ph ph-cube' },
    { name = 'oil',     localeKey = 'item_oil',     image = 'oil.webp',     category = 'dry', grill = false, fryer = false, cost = 5, weight = 1.0, supplierCategory = 'Pantry', icon = 'ph ph-drop' },
    { name = 'ketchup', localeKey = 'item_ketchup', image = 'ketchup.webp', category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.4, supplierCategory = 'Pantry', icon = 'ph ph-drop' },
    { name = 'ketchup_portion', localeKey = 'item_ketchup_portion', image = 'ketchup_portion.webp', category = 'dry', grill = false, fryer = false, cost = 0, icon = 'ph ph-drop' },
    { name = 'mayo',    localeKey = 'item_mayo',    image = 'mayo.webp',    category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.4, supplierCategory = 'Pantry', icon = 'ph ph-drop' },
    { name = 'mustard', localeKey = 'item_mustard', image = 'mustard.webp', category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.4, supplierCategory = 'Pantry', icon = 'ph ph-drop' },
    { name = 'mustard_portion', localeKey = 'item_mustard_portion', image = 'mustard_portion.webp', category = 'dry', grill = false, fryer = false, cost = 0, icon = 'ph ph-drop' },
    { name = 'salt',    localeKey = 'item_salt',    image = 'salt.webp',    category = 'dry', grill = false, fryer = false, cost = 1, weight = 0.1, supplierCategory = 'Pantry', icon = 'ph ph-cylinder' },
    { name = 'onion',   localeKey = 'item_onion',   image = 'onion.webp',   category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.2, supplierCategory = 'Veggies', icon = 'ph ph-circle' },
    { name = 'pickle',  localeKey = 'item_pickle',  image = 'pickle.webp',  category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.3, supplierCategory = 'Veggies', icon = 'ph ph-cylinder' },
    { name = 'burger_bun',  localeKey = 'item_burger_bun',  image = 'burger_bun.webp',  category = 'dry', grill = false, fryer = false, cost = 5, weight = 0.1, supplierCategory = 'Pantry', icon = 'ph ph-package' },
    -- ── Drinks ───────────────────────────────────────────────────────────────
    { name = 'cola',    localeKey = 'drink_cola',   image = 'cola.webp',    category = 'general', grill = false, fryer = false, cost = 2, weight = 0.3, supplierCategory = 'Drinks', icon = 'ph ph-glass' , thirst = 35 },
    { name = 'fanta',   localeKey = 'drink_fanta',  image = 'fanta.webp',   category = 'general', grill = false, fryer = false, cost = 2, weight = 0.3, supplierCategory = 'Drinks', icon = 'ph ph-glass' },
    { name = 'sprite',  localeKey = 'drink_sprite', image = 'sprite.webp',  category = 'general', grill = false, fryer = false, cost = 2, weight = 0.3, supplierCategory = 'Drinks', icon = 'ph ph-glass' },
    { name = 'drpepper', localeKey = 'drink_drpepper', image = 'drpepper.webp', category = 'general', grill = false, fryer = false, cost = 2, weight = 0.3, supplierCategory = 'Drinks', icon = 'ph ph-glass' },
    { name = 'water',   localeKey = 'drink_water',  image = 'water.webp',   category = 'general', grill = false, fryer = false, cost = 1, weight = 0.5, supplierCategory = 'Drinks', icon = 'ph ph-drop' , thirst = 40 },
    { name = 'soda_syrup', localeKey = 'item_soda_syrup', image = 'soda_syrup.webp', category = 'dry', grill = false, fryer = false, cost = 3, weight = 1.0, supplierCategory = 'Syrups', icon = 'ph ph-flask' },
    
    -- ── Dispenser System Items ───────────────────────────────────────────────
    { name = 'cola_syrup', localeKey = 'item_cola_syrup', image = 'cola_syrup.webp', category = 'dry', grill = false, fryer = false, cost = 15, weight = 2.0, supplierCategory = 'Syrups', icon = 'ph ph-flask' },
    { name = 'orange_syrup', localeKey = 'item_orange_syrup', image = 'orange_syrup.webp', category = 'dry', grill = false, fryer = false, cost = 15, weight = 2.0, supplierCategory = 'Syrups', icon = 'ph ph-flask' },
    { name = 'drpepper_syrup', localeKey = 'item_drpepper_syrup', image = 'drpepper_syrup.webp', category = 'dry', grill = false, fryer = false, cost = 15, weight = 2.0, supplierCategory = 'Syrups', icon = 'ph ph-flask' },
    { name = 'sprite_syrup', localeKey = 'item_sprite_syrup', image = 'sprite_syrup.webp', category = 'dry', grill = false, fryer = false, cost = 15, weight = 2.0, supplierCategory = 'Syrups', icon = 'ph ph-flask' },
    { name = 'co2_cylinder', localeKey = 'item_co2_cylinder', image = 'co2_cylinder.webp', category = 'dry', grill = false, fryer = false, cost = 20, weight = 5.0, supplierCategory = 'Syrups', icon = 'ph ph-wind' },
    { name = 'cleaning_cloth', localeKey = 'item_cleaning_cloth', image = 'cleaning_cloth.webp', category = 'dry', grill = false, fryer = false, cost = 5, weight = 0.2, supplierCategory = 'Others', icon = 'ph ph-broom' },
    
    -- ── Drink Ingredients / Fruits ───────────────────────────────────────────
    { name = 'coffee_beans', localeKey = 'item_coffee_beans', image = 'coffee_beans.webp', category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.5, supplierCategory = 'Pantry', icon = 'ph ph-coffee-bean' },
    { name = 'milk',         localeKey = 'item_milk',         image = 'milk.webp',         category = 'dry', grill = false, fryer = false, cost = 2, weight = 1.0, supplierCategory = 'Pantry', icon = 'ph ph-drop' },
    { name = 'coffee',       localeKey = 'item_coffee',       image = 'coffee.webp',       category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-coffee' , thirst = 25 },
    { name = 'latte',        localeKey = 'item_latte',        image = 'latte.webp',        category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-coffee' , thirst = 30 },
    { name = 'espresso',     localeKey = 'item_espresso',     image = 'espresso.webp',     category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-coffee' , thirst = 20 },
    { name = 'sugar',       localeKey = 'item_sugar',       image = 'sugar.webp',       category = 'dry', grill = false, fryer = false, cost = 1, weight = 0.5, supplierCategory = 'Pantry', icon = 'ph ph-stack' },
    { name = 'apple',       localeKey = 'item_apple',       image = 'apple.webp',       category = 'veg', grill = false, fryer = false, cost = 2, weight = 0.3, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'orange',      localeKey = 'item_orange',      image = 'orange.webp',      category = 'veg', grill = false, fryer = false, cost = 2, weight = 0.3, supplierCategory = 'Veggies', icon = 'ph ph-circle' },
    { name = 'strawberry',  localeKey = 'item_strawberry',  image = 'strawberry.webp',  category = 'veg', grill = false, fryer = false, cost = 3, weight = 0.2, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'lemon',       localeKey = 'item_lemon',       image = 'lemon.webp',       category = 'veg', grill = false, fryer = false, cost = 1, weight = 0.2, supplierCategory = 'Veggies', icon = 'ph ph-circle' },

    -- Fruits & Veggies
    { name = 'cherry',      localeKey = 'item_cherry',      image = 'cherry.webp',      category = 'veg', grill = false, fryer = false, cost = 2, weight = 0.2, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'lime',        localeKey = 'item_lime',        image = 'lime.webp',        category = 'veg', grill = false, fryer = false, cost = 2, weight = 0.2, supplierCategory = 'Veggies', icon = 'ph ph-circle' },
    { name = 'pineapple',   localeKey = 'item_pineapple',   image = 'pineapple.webp',   category = 'veg', grill = false, fryer = false, cost = 3, weight = 1.5, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'coconut',     localeKey = 'item_coconut',     image = 'coconut.webp',     category = 'veg', grill = false, fryer = false, cost = 3, weight = 1.0, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'grape',       localeKey = 'item_grape',       image = 'grape.webp',       category = 'veg', grill = false, fryer = false, cost = 2, weight = 0.5, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'peach',       localeKey = 'item_peach',       image = 'peach.webp',       category = 'veg', grill = false, fryer = false, cost = 2, weight = 0.4, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'mint',        localeKey = 'item_mint',        image = 'mint.webp',        category = 'veg', grill = false, fryer = false, cost = 1, weight = 0.1, supplierCategory = 'Veggies', icon = 'ph ph-leaf' },
    { name = 'vanilla',     localeKey = 'item_vanilla',     image = 'vanilla.webp',     category = 'veg', grill = false, fryer = false, cost = 2, weight = 0.1, supplierCategory = 'Veggies', icon = 'ph ph-leaf' },
    { name = 'pepper',      localeKey = 'item_pepper',      image = 'pepper.webp',      category = 'veg', grill = false, fryer = false, cost = 1, weight = 0.1, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'blueberry',   localeKey = 'item_blueberry',   image = 'blueberry.webp',   category = 'veg', grill = false, fryer = false, cost = 2, weight = 0.3, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'carrot',      localeKey = 'item_carrot',      image = 'carrot.webp',      category = 'veg', grill = false, fryer = false, cost = 1, weight = 0.2, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'cranberry',   localeKey = 'item_cranberry',   image = 'cranberry.webp',   category = 'veg', grill = false, fryer = false, cost = 2, weight = 0.3, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'watermelon',  localeKey = 'item_watermelon',  image = 'watermelon.webp',  category = 'veg', grill = false, fryer = false, cost = 3, weight = 3.0, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'banana',      localeKey = 'item_banana',      image = 'banana.webp',      category = 'veg', grill = false, fryer = false, cost = 2, weight = 0.3, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'maracuja',    localeKey = 'item_maracuja',    image = 'maracuja.webp',    category = 'veg', grill = false, fryer = false, cost = 2, weight = 0.3, supplierCategory = 'Veggies', icon = 'ph ph-circle' },
    { name = 'kiwi',        localeKey = 'item_kiwi',        image = 'kiwi.webp',        category = 'veg', grill = false, fryer = false, cost = 2, weight = 0.2, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'grapefruit',  localeKey = 'item_grapefruit',  image = 'grapefruit.webp',  category = 'veg', grill = false, fryer = false, cost = 2, weight = 0.4, supplierCategory = 'Veggies', icon = 'ph ph-circle' },
    { name = 'plum',        localeKey = 'item_plum',        image = 'plum.webp',        category = 'veg', grill = false, fryer = false, cost = 2, weight = 0.2, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'avokado',     localeKey = 'item_avokado',     image = 'avokado.webp',     category = 'veg', grill = false, fryer = false, cost = 3, weight = 0.3, supplierCategory = 'Veggies', icon = 'ph ph-package' },
    { name = 'cucumber',    localeKey = 'item_cucumber',    image = 'cucumber.webp',    category = 'veg', grill = false, fryer = false, cost = 1, weight = 0.3, supplierCategory = 'Veggies', icon = 'ph ph-cylinder' },

    -- Pantry / Dry
    { name = 'ice',         localeKey = 'item_ice',         image = 'ice.webp',         category = 'dry', grill = false, fryer = false, cost = 1, weight = 1.0, supplierCategory = 'Pantry', icon = 'ph ph-icicles' },
    { name = 'alcohol',     localeKey = 'item_alcohol',     image = 'alcohol.webp',     category = 'dry', grill = false, fryer = false, cost = 3, weight = 0.7, supplierCategory = 'Alcohol', icon = 'ph ph-wine-bottle' },
    { name = 'soda',        localeKey = 'item_soda',        image = 'soda.webp',        category = 'dry', grill = false, fryer = false, cost = 1, weight = 0.4, supplierCategory = 'Pantry', icon = 'ph ph-drop' , thirst = 35 },
    { name = 'milk',        localeKey = 'item_milk',        image = 'milk.webp',        category = 'dry', grill = false, fryer = false, cost = 2, weight = 1.0, supplierCategory = 'Pantry', icon = 'ph ph-jug-detergent' },
    { name = 'espresso',    localeKey = 'item_espresso',    image = 'espresso.webp',    category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.2, supplierCategory = 'Pantry', icon = 'ph ph-mug-hot' },
    { name = 'rawcoffee',   localeKey = 'item_rawcoffee',   image = 'rawcoffee.webp',   category = 'dry', grill = false, fryer = false, cost = 1, weight = 0.5, supplierCategory = 'Pantry', icon = 'ph ph-plant' },
    { name = 'flour',       localeKey = 'item_flour',       image = 'flour.webp',       category = 'dry', grill = false, fryer = false, cost = 1, weight = 1.0, supplierCategory = 'Pantry', icon = 'ph ph-sack' },
    { name = 'spice',       localeKey = 'item_spice',       image = 'spice.webp',       category = 'dry', grill = false, fryer = false, cost = 1, weight = 0.1, supplierCategory = 'Pantry', icon = 'ph ph-package' },
    { name = 'tomatopaste', localeKey = 'item_tomatopaste', image = 'tomatopaste.webp', category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.5, supplierCategory = 'Pantry', icon = 'ph ph-jar' },
    { name = 'noodles',     localeKey = 'item_noodles',     image = 'noodles.webp',     category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.3, supplierCategory = 'Pantry', icon = 'ph ph-cooking-pot' },
    { name = 'boba',        localeKey = 'item_boba',        image = 'boba.webp',        category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.5, supplierCategory = 'Pantry', icon = 'ph ph-circle-dot' },
    { name = 'caramel',     localeKey = 'item_caramel',     image = 'caramel.webp',     category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.4, supplierCategory = 'Pantry', icon = 'ph ph-drop' },
    { name = 'chocolate',   localeKey = 'item_chocolate',   image = 'chocolate.webp',   category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.3, supplierCategory = 'Pantry', icon = 'ph ph-package' },
    { name = 'rice',        localeKey = 'item_rice',        image = 'rice.webp',        category = 'dry', grill = false, fryer = false, cost = 1, weight = 1.0, supplierCategory = 'Pantry', icon = 'ph ph-package' },
    { name = 'nori',        localeKey = 'item_nori',        image = 'nori.webp',        category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.1, supplierCategory = 'Pantry', icon = 'ph ph-leaf' },
    { name = 'tofu',        localeKey = 'item_tofu',        image = 'tofu.webp',        category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.4, supplierCategory = 'Pantry', icon = 'ph ph-cube' },
    { name = 'tortilla',    localeKey = 'item_tortilla',    image = 'tortilla.webp',    category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.3, supplierCategory = 'Pantry', icon = 'ph ph-package' },
    { name = 'cheddarcheese', localeKey = 'item_cheddarcheese', image = 'cheddarcheese.webp', category = 'dry', grill = false, fryer = false, cost = 3, weight = 0.3, supplierCategory = 'Pantry', icon = 'ph ph-cube' },
    { name = 'guacamolesauce', localeKey = 'item_guacamolesauce', image = 'guacamolesauce.webp', category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.4, supplierCategory = 'Pantry', icon = 'ph ph-cooking-pot' },
    { name = 'tacosauce',   localeKey = 'item_tacosauce',   image = 'tacosauce.webp',   category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.4, supplierCategory = 'Pantry', icon = 'ph ph-drop' },
    { name = 'sandwichbread', localeKey = 'item_sandwichbread', image = 'sandwichbread.webp', category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.2, supplierCategory = 'Pantry', icon = 'ph ph-package' },
    
    -- Pizza Ingredients
    { name = 'pizza_dough', localeKey = 'item_pizza_dough', image = 'pizza_dough.webp', category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.3, supplierCategory = 'Pantry', icon = 'ph ph-package' },
    { name = 'pizza_sauce', localeKey = 'item_pizza_sauce', image = 'pizza_sauce.webp', category = 'dry', grill = false, fryer = false, cost = 2, weight = 0.4, supplierCategory = 'Pantry', icon = 'ph ph-drop' },
    { name = 'mozzarella',  localeKey = 'item_mozzarella',  image = 'mozzarella.webp',  category = 'dry', grill = false, fryer = false, cost = 3, weight = 0.3, supplierCategory = 'Pantry', icon = 'ph ph-cube' },
    { name = 'mushroom',    localeKey = 'item_mushroom',    image = 'mushroom.webp',    category = 'veg', grill = false, fryer = false, cost = 2, weight = 0.2, supplierCategory = 'Veggies', icon = 'ph ph-package' },


    -- Meats / Proteins
    { name = 'chicken',     localeKey = 'item_chicken',     image = 'chicken.webp',     category = 'meat', grill = false, fryer = false, cost = 3, weight = 0.5, supplierCategory = 'Meat', icon = 'ph ph-bone' },
    { name = 'tuna',        localeKey = 'item_tuna',        image = 'tuna.webp',        category = 'meat', grill = false, fryer = false, cost = 3, weight = 0.5, supplierCategory = 'Meat', icon = 'ph ph-package' },
    { name = 'sausage_brat',localeKey = 'item_sausage_brat',image = 'sausage_brat.webp',category = 'meat', grill = false, fryer = false, cost = 3, weight = 0.5, supplierCategory = 'Meat', icon = 'ph ph-package' },
    { name = 'sausage',     localeKey = 'item_sausage',     image = 'sausage.webp',     category = 'meat', grill = false, fryer = false, cost = 2, weight = 0.5, supplierCategory = 'Meat', icon = 'ph ph-package' },
    { name = 'raw_sausage', localeKey = 'item_raw_sausage', image = 'raw_sausage.webp',     category = 'meat', grill = true, fryer = false, cost = 2, weight = 0.5, supplierCategory = 'Meat', icon = 'ph ph-package', cookedItem = 'cooked_sausage', propType = 'tongs', models = { cooking = "aty_sausage_raw", done = "aty_sausage_done", burnt = "aty_sausage_burnt" } },
    { name = 'cooked_sausage', localeKey = 'item_cooked_sausage', image = 'cooked_sausage.webp', category = 'meat', grill = false, fryer = false, cost = 0, icon = 'ph ph-package', propType = 'tongs' , hunger = 25 },
    { name = 'fish',        localeKey = 'item_fish',        image = 'fish.webp',        category = 'meat', grill = false, fryer = false, cost = 3, weight = 0.5, supplierCategory = 'Meat', icon = 'ph ph-package' },
    { name = 'egg',         localeKey = 'item_egg',         image = 'egg.webp',         category = 'meat', grill = false, fryer = false, cost = 1, weight = 0.3, supplierCategory = 'Meat', icon = 'ph ph-egg' },

    -- ── Finished Products (tgiann-food-jobs) ──────────────────────────────────
    -- Pizzas & Slices
    { name = 'raw_frozen_pizza_margarita', localeKey = 'item_raw_frozen_pizza_margarita', image = 'raw_frozen_pizza_margarita.webp', category = 'general', grill = false, fryer = false, pizzaOven = true, propType = 'pizzabox', cookedItem = 'pizza_margarita', cost = 5, weight = 1.0, supplierCategory = 'Pantry', icon = 'ph ph-pizza' },
    { name = 'raw_frozen_pizza_mushroom', localeKey = 'item_raw_frozen_pizza_mushroom', image = 'raw_frozen_pizza_mushroom.webp', category = 'general', grill = false, fryer = false, pizzaOven = true, propType = 'pizzabox', cookedItem = 'pizza_mushroom', cost = 5, weight = 1.0, supplierCategory = 'Pantry', icon = 'ph ph-pizza' },
    { name = 'raw_frozen_pizza_sausage', localeKey = 'item_raw_frozen_pizza_sausage', image = 'raw_frozen_pizza_sausage.webp', category = 'general', grill = false, fryer = false, pizzaOven = true, propType = 'pizzabox', cookedItem = 'pizza_sausage', cost = 5, weight = 1.0, supplierCategory = 'Pantry', icon = 'ph ph-pizza' },
    { name = 'cooked_frozen_pizza', localeKey = 'item_cooked_frozen_pizza', image = 'cooked_frozen_pizza.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-pizza' , hunger = 40 },
    { name = 'pizza_margarita', localeKey = 'item_pizza_margarita', image = 'pizza_margarita.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-pizza' , hunger = 45 , pizzaBox = true },
    { name = 'pizza_mushroom',  localeKey = 'item_pizza_mushroom',  image = 'pizza_mushroom.webp',  category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-pizza' , hunger = 45 , pizzaBox = true },
    { name = 'pizza_sausage',   localeKey = 'item_pizza_sausage',   image = 'pizza_sausage.webp',   category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-pizza' , hunger = 45 , pizzaBox = true },
    
    { name = 'slice_margarita', localeKey = 'item_slice_margarita', image = 'slice_margarita.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-pizza' , hunger = 12 },
    { name = 'slice_mushroom',  localeKey = 'item_slice_mushroom',  image = 'slice_mushroom.webp',  category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-pizza' , hunger = 12 },
    { name = 'slice_sausage',   localeKey = 'item_slice_sausage',   image = 'slice_sausage.webp',   category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-pizza' , hunger = 12 },

    { name = 'beeftaco', localeKey = 'item_beeftaco', image = 'beeftaco.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-hamburger' },
    { name = 'chickentaco', localeKey = 'item_chickentaco', image = 'chickentaco.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-hamburger' },
    { name = 'quesadilla', localeKey = 'item_quesadilla', image = 'quesadilla.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-hamburger' },
    { name = 'sandwich', localeKey = 'item_sandwich', image = 'sandwich.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-hamburger' },
    { name = 'chickenburger', localeKey = 'item_chickenburger', image = 'chickenburger.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-hamburger' },
    { name = 'burger_2x', localeKey = 'item_burger_2x', image = 'burger_2x.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-hamburger' },
    { name = 'burger_3x', localeKey = 'item_burger_3x', image = 'burger_3x.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-hamburger' },
    { name = 'burger_4x', localeKey = 'item_burger_4x', image = 'burger_4x.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-hamburger' },

    { name = 'orange_juice', localeKey = 'item_orange_juice', image = 'orange_juice.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' , thirst = 35 },
    { name = 'watermelon_juice', localeKey = 'item_watermelon_juice', image = 'watermelon_juice.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' , thirst = 35 },
    { name = 'tomato_juice', localeKey = 'item_tomato_juice', image = 'tomato_juice.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' , thirst = 35 },
    { name = 'pineapple_juice', localeKey = 'item_pineapple_juice', image = 'pineapple_juice.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' , thirst = 35 },
    { name = 'lemonade_juice', localeKey = 'item_lemonade_juice', image = 'lemonade_juice.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' , thirst = 35 },
    { name = 'cranberry_juice', localeKey = 'item_cranberry_juice', image = 'cranberry_juice.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' , thirst = 35 },
    { name = 'carrot_juice', localeKey = 'item_carrot_juice', image = 'carrot_juice.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' , thirst = 35 },
    { name = 'sprunk', localeKey = 'item_sprunk', image = 'sprunk.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' },
    { name = 'ecola', localeKey = 'item_ecola', image = 'ecola.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' },
    { name = 'sprunklight', localeKey = 'item_sprunklight', image = 'sprunklight.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' },
    { name = 'ecolalight', localeKey = 'item_ecolalight', image = 'ecolalight.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' },
    { name = 'bubbletea_strawberry', localeKey = 'item_bubbletea_strawberry', image = 'bubbletea_strawberry.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' , thirst = 30 },
    { name = 'bubbletea_cola', localeKey = 'item_bubbletea_cola', image = 'bubbletea_cola.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' , thirst = 30 },
    { name = 'bubbletea_green', localeKey = 'item_bubbletea_green', image = 'bubbletea_green.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' , thirst = 30 },
    { name = 'bubbletea_caramel', localeKey = 'item_bubbletea_caramel', image = 'bubbletea_caramel.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' , thirst = 30 },
    { name = 'bubbletea_milk', localeKey = 'item_bubbletea_milk', image = 'bubbletea_milk.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-glass' , thirst = 30 },
    { name = 'chocolate_donut', localeKey = 'item_chocolate_donut', image = 'chocolate_donut.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'strawberry_donut', localeKey = 'item_strawberry_donut', image = 'strawberry_donut.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'lemon_donut', localeKey = 'item_lemon_donut', image = 'lemon_donut.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'mint_donut', localeKey = 'item_mint_donut', image = 'mint_donut.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'cherry_donut', localeKey = 'item_cherry_donut', image = 'cherry_donut.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'creme_donut', localeKey = 'item_creme_donut', image = 'creme_donut.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'blueberry_donut', localeKey = 'item_blueberry_donut', image = 'blueberry_donut.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'orange_macaroon', localeKey = 'item_orange_macaroon', image = 'orange_macaroon.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'strawberry_macaroon', localeKey = 'item_strawberry_macaroon', image = 'strawberry_macaroon.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'mint_macaroon', localeKey = 'item_mint_macaroon', image = 'mint_macaroon.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'blueberry_macaroon', localeKey = 'item_blueberry_macaroon', image = 'blueberry_macaroon.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'berry_muffin', localeKey = 'item_berry_muffin', image = 'berry_muffin.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'mint_muffin', localeKey = 'item_mint_muffin', image = 'mint_muffin.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'strawberry_muffin', localeKey = 'item_strawberry_muffin', image = 'strawberry_muffin.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'orange_muffin', localeKey = 'item_orange_muffin', image = 'orange_muffin.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'banana_muffin', localeKey = 'item_banana_muffin', image = 'banana_muffin.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'chocolate_cheesecake', localeKey = 'item_chocolate_cheesecake', image = 'chocolate_cheesecake.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'strawberry_cake', localeKey = 'item_strawberry_cake', image = 'strawberry_cake.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'bmochi', localeKey = 'item_bmochi', image = 'bmochi.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'gmochi', localeKey = 'item_gmochi', image = 'gmochi.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'omochi', localeKey = 'item_omochi', image = 'omochi.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'pmochi', localeKey = 'item_pmochi', image = 'pmochi.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'berry_icecream', localeKey = 'item_berry_icecream', image = 'berry_icecream.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'bubblegum_icecream', localeKey = 'item_bubblegum_icecream', image = 'bubblegum_icecream.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'caramel_icecream', localeKey = 'item_caramel_icecream', image = 'caramel_icecream.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'chocolate_icecream', localeKey = 'item_chocolate_icecream', image = 'chocolate_icecream.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'chocolate_strawberry_icecream', localeKey = 'item_chocolate_strawberry_icecream', image = 'chocolate_strawberry_icecream.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'mint_icecream', localeKey = 'item_mint_icecream', image = 'mint_icecream.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'strawberry_icecream', localeKey = 'item_strawberry_icecream', image = 'strawberry_icecream.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'strawberry_mint_icecream', localeKey = 'item_strawberry_mint_icecream', image = 'strawberry_mint_icecream.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'strawberry_vanilla_icecream', localeKey = 'item_strawberry_vanilla_icecream', image = 'strawberry_vanilla_icecream.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'vanilla_icecream', localeKey = 'item_vanilla_icecream', image = 'vanilla_icecream.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'vanilla_berry_icecream', localeKey = 'item_vanilla_berry_icecream', image = 'vanilla_berry_icecream.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'vanilla_mint_icecream', localeKey = 'item_vanilla_mint_icecream', image = 'vanilla_mint_icecream.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-ice-cream' },
    { name = 'frenchfries', localeKey = 'item_frenchfries', image = 'frenchfries.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-cooking-pot' , hunger = 20 },
    { name = 'serratedfrenchfries', localeKey = 'item_serratedfrenchfries', image = 'serratedfrenchfries.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-cooking-pot' , hunger = 20 },
    { name = 'tomato_soup', localeKey = 'item_tomato_soup', image = 'tomato_soup.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-cooking-pot' },
    { name = 'pumpkin_soup', localeKey = 'item_pumpkin_soup', image = 'pumpkin_soup.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-cooking-pot' },
    { name = 'miso', localeKey = 'item_miso', image = 'miso.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-cooking-pot' },
    { name = 'vegetable_ramen', localeKey = 'item_vegetable_ramen', image = 'vegetable_ramen.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-cooking-pot' },
    { name = 'ramen', localeKey = 'item_ramen', image = 'ramen.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-cooking-pot' },
    { name = 'margaritapizza', localeKey = 'item_margaritapizza', image = 'margaritapizza.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-pizza' , hunger = 45 },
    { name = 'mushroompizza', localeKey = 'item_mushroompizza', image = 'mushroompizza.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-pizza' , hunger = 45 },
    { name = 'chickenpizza', localeKey = 'item_chickenpizza', image = 'chickenpizza.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-pizza' , hunger = 45 },
    { name = 'tunapizza', localeKey = 'item_tunapizza', image = 'tunapizza.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-pizza' , hunger = 45 },
    { name = 'sausagepizza', localeKey = 'item_sausagepizza', image = 'sausagepizza.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-pizza' , hunger = 45 },
    { name = 'uwupizza', localeKey = 'item_uwupizza', image = 'uwupizza.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-pizza' , hunger = 45 },
    { name = 'avosushi', localeKey = 'item_avosushi', image = 'avosushi.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-package-fins' },
    { name = 'tonsushi', localeKey = 'item_tonsushi', image = 'tonsushi.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-package-fins' },
    { name = 'coffee', localeKey = 'item_coffee', image = 'coffee.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-mug-hot' },
    { name = 'coffee_1x', localeKey = 'item_coffee_1x', image = 'coffee_1x.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-mug-hot' },
    { name = 'coffee_2x', localeKey = 'item_coffee_2x', image = 'coffee_2x.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-mug-hot' },
    { name = 'coffee_3x', localeKey = 'item_coffee_3x', image = 'coffee_3x.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-mug-hot' },
    { name = 'mocha', localeKey = 'item_mocha', image = 'mocha.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-mug-hot' , thirst = 30 },
    { name = 'latte', localeKey = 'item_latte', image = 'latte.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-mug-hot' },
    { name = 'latte_macchiato', localeKey = 'item_latte_macchiato', image = 'latte_macchiato.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-mug-hot' },
    { name = 'cappuccino', localeKey = 'item_cappuccino', image = 'cappuccino.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-mug-hot' , thirst = 30 },
    { name = 'nekolatte', localeKey = 'item_nekolatte', image = 'nekolatte.webp', category = 'general', grill = false, fryer = false, cost = 0, icon = 'ph ph-mug-hot' },
    
    -- ── Microwave Items ──────────────────────────────────────────────────────
    { name = 'frozen_lasagna', localeKey = 'item_frozen_lasagna', image = 'frozen_lasagna.webp', category = 'meat', microwave = true, grill = false, fryer = false, cost = 12, weight = 0.6, supplierCategory = 'Microwave', icon = 'ph ph-pizza', cookedItem = 'cooked_lasagna' },
    { name = 'cooked_lasagna', localeKey = 'item_cooked_lasagna', image = 'cooked_lasagna.webp', category = 'meat', grill = false, fryer = false, cost = 0, icon = 'ph ph-pizza' , hunger = 45 },
    { name = 'frozen_pizza', localeKey = 'item_frozen_pizza', image = 'frozen_pizza.webp', category = 'dry', microwave = true, grill = false, fryer = false, cost = 8, weight = 0.5, supplierCategory = 'Microwave', icon = 'ph ph-pizza', cookedItem = 'cooked_frozen_pizza' },
    { name = 'cooked_frozen_pizza', localeKey = 'item_cooked_frozen_pizza', image = 'cooked_frozen_pizza.webp', category = 'dry', grill = false, fryer = false, cost = 0, icon = 'ph ph-pizza' },
    { name = 'frozen_macncheese', localeKey = 'item_frozen_macncheese', image = 'frozen_macncheese.webp', category = 'dry', microwave = true, grill = false, fryer = false, cost = 6, weight = 0.4, supplierCategory = 'Microwave', icon = 'ph ph-cooking-pot', cookedItem = 'cooked_macncheese' },
    { name = 'cooked_macncheese', localeKey = 'item_cooked_macncheese', image = 'cooked_macncheese.webp', category = 'dry', grill = false, fryer = false, cost = 0, icon = 'ph ph-cooking-pot' , hunger = 40 },

    -- ── Consumables / Macros & Medical ───────────────────────────────────────
    { name = 'burger', localeKey = 'item_burger', image = 'burger.webp', category = 'general', cost = 0, carbs = 30, protein = 15, fat = 25, allergens = {"gluten"}, icon = "ph ph-hamburger" },
    { name = 'water_bottle', localeKey = 'item_water_bottle', image = 'water_bottle.webp', category = 'general', cost = 5, supplierCategory = 'Drinks', weight = 0.5, carbs = 0, protein = 0, fat = 0, allergens = {}, icon = "ph ph-drop" },
    { name = 'peanut_butter', localeKey = 'item_peanut_butter', image = 'peanut_butter.webp', category = 'general', cost = 8, supplierCategory = 'Pantry', weight = 0.5, carbs = 10, protein = 10, fat = 30, allergens = {"peanut"}, icon = "ph ph-jar" },
    { name = 'steak', localeKey = 'item_steak', image = 'steak.webp', category = 'general', cost = 0, carbs = 0, protein = 40, fat = 20, allergens = {}, icon = "ph ph-bone" , hunger = 55 },
    { name = 'pizza', localeKey = 'item_pizza', image = 'pizza.webp', category = 'general', cost = 0, carbs = 40, protein = 15, fat = 30, allergens = {"gluten", "lactose"}, icon = "ph ph-pizza" },
    { name = 'epipen', localeKey = 'item_epipen', image = 'epipen.webp', category = 'general', cost = 100, supplierCategory = 'Others', weight = 0.1, isAntidote = true, icon = "ph ph-syringe" },
}

-- ─── Helper Functions ─────────────────────────────────────────────────────────

-- Build a lookup table: { itemName = itemDef, ... }
Config.ItemMap = {}
for _, item in ipairs(Config.Items) do
    Config.ItemMap[item.name] = item
end

-- Get all item names
function Config.GetAllItemNames()
    local result = {}
    for _, item in ipairs(Config.Items) do
        result[#result + 1] = item.name
    end
    return result
end

-- Get lookup set (name = true) for all items
function Config.GetAllItemSet()
    local result = {}
    for _, item in ipairs(Config.Items) do
        result[item.name] = true
    end
    return result
end

-- Check if item is a grillable meat type
function Config.IsGrillItem(name)
    local item = Config.ItemMap[name]
    return item and item.grill == true
end

-- Check if item is a fryer type
function Config.IsFryerItem(name)
    local item = Config.ItemMap[name]
    return item and item.fryer == true
end

-- Check if item is a microwave type
function Config.IsMicrowaveItem(name)
    local item = Config.ItemMap[name]
    return item and item.microwave == true
end

-- Whole words of an item name that make it metal, so "frying_pan" is and "pancake" is not.
-- The microwave used to look for the letters anywhere in the name, and exploded for pancakes,
-- panini and anything else with "pan", "fork" or "foil" inside a longer word.
local METAL_WORDS = {
    fork = true, spoon = true, knife = true, metal = true, steel = true,
    foil = true, spatula = true, basket = true, pan = true,
}

function Config.IsMetallicItem(name)
    if type(name) ~= 'string' then return false end
    local item = Config.ItemMap[name]
    if item and item.metallic then return true end
    for word in string.gmatch(string.lower(name), "[^_%s%-]+") do
        if METAL_WORDS[word] then return true end
    end
    return false
end

-- Check if item is of meat category
function Config.IsMeat(name)
    local item = Config.ItemMap[name]
    return item and item.category == 'meat'
end

-- Get locale label for an item (requires Locales table)
function Config.GetItemLabel(name)
    local item = Config.ItemMap[name]
    if item and Locales and Locales[item.localeKey] then
        return Locales[item.localeKey]
    end
    return name
end

-- Build NUI-ready item list (array of plain tables for JSON)
function Config.BuildNUIItemList()
    local result = {}
    for _, item in ipairs(Config.Items) do
        result[#result + 1] = {
            name          = item.name,
            localeKey     = item.localeKey,
            image         = item.image,
            category      = item.category,
            propType      = item.propType,
            expirySeconds = item.spoilTime,
            -- Which stations this item can be cooked at. The storage panels decide
            -- whether to offer "take into your hands" from these; without them an item
            -- with no cosmetic hand prop (a frozen pizza) could only go to inventory,
            -- so it could never be put into the oven at all.
            grill         = item.grill == true,
            fryer         = item.fryer == true,
            pizzaOven     = item.pizzaOven == true,
        }
    end
    return result
end

-- Apply default spoilage times based on category if not explicitly set
for _, item in ipairs(Config.Items) do
    if item.spoilTime == nil and Config.SpoilTimes and Config.SpoilTimes[item.category] then
        item.spoilTime = Config.SpoilTimes[item.category]
    end
end

