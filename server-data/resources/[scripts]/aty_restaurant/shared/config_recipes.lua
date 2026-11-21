-- Defensive: these files only extend Config, they never own it. If anything earlier in
-- the shared bundle fails to load, this keeps the failure pointing at the real cause
-- instead of raising "attempt to index a nil value (global 'Config')" here.
Config = Config or {}

-- ==========================================
-- Recipes & Cooking Configuration
-- ==========================================

-- Meat specific cooking stages (Total cook time for meats is the sum of these)
Config.MeatCookTimes = {
    Rare = 10000,     -- Time from raw to rare
    Medium = 15000,   -- Time from rare to medium
    WellDone = 25000  -- Time from medium to well_done
}

-- NOTE: every key here MUST be a real item name from Config.Items, otherwise the
-- microwave silently refuses to cook it (the station looks loaded but never starts).
Config.MicrowaveRecipes = {
    ['frozen_lasagna'] = { optimalPower = 900, optimalTime = 20, minPerfect = 15000, maxPerfect = 22000, explosionLimit = 40000, cookedItem = 'cooked_lasagna' },
    ['frozen_macncheese'] = { optimalPower = 600, optimalTime = 15, minPerfect = 8000, maxPerfect = 12000, explosionLimit = 25000, cookedItem = 'cooked_macncheese' },
    ['frozen_pizza'] = { optimalPower = 900, optimalTime = 15, minPerfect = 12000, maxPerfect = 18000, explosionLimit = 30000, cookedItem = 'cooked_frozen_pizza' },
    ['raw_frozen_pizza_margarita'] = { optimalPower = 900, optimalTime = 15, minPerfect = 12000, maxPerfect = 18000, explosionLimit = 30000, cookedItem = 'pizza_margarita' },
    ['raw_frozen_pizza_mushroom'] = { optimalPower = 900, optimalTime = 15, minPerfect = 12000, maxPerfect = 18000, explosionLimit = 30000, cookedItem = 'pizza_mushroom' },
    ['raw_frozen_pizza_sausage'] = { optimalPower = 900, optimalTime = 15, minPerfect = 12000, maxPerfect = 18000, explosionLimit = 30000, cookedItem = 'pizza_sausage' }
}

-- ─── Recipe Output Items (Selectable Output for Custom Recipes) ──────────────
Config.RecipeOutputItems = {
    Mains = {
        { id = 'cheeseburger', label = 'Cheese Burger' },
        { id = 'hamburger', label = 'Hamburger' },
        { id = 'hotdog', label = 'Hotdog' },
        { id = 'beeftaco', label = 'Beef Taco' },
        { id = 'chickentaco', label = 'Chicken Taco' },
        { id = 'quesadilla', label = 'Quesadilla' },
        { id = 'sandwich', label = 'Sandwich' },
        { id = 'chickenburger', label = 'Chicken Burger' },
        { id = 'burger_2x', label = 'Double Burger' },
        { id = 'burger_3x', label = 'Triple Burger' },
        { id = 'burger_4x', label = 'Quad Burger' },
        { id = 'cooked_lasagna', label = 'Lasagna' },
        { id = 'cooked_macncheese', label = 'Mac & Cheese' },
    },
    Drinks = {
        { id = 'fruit_drink', label = 'Fruit Drink' },
        { id = 'syrup_drink', label = 'Syrup Drink' },
        { id = 'water', label = 'Water' },
        { id = 'water_bottle', label = 'Water Bottle' },
        { id = 'orange_juice', label = 'Orange Juice' },
        { id = 'watermelon_juice', label = 'Watermelon Juice' },
        { id = 'tomato_juice', label = 'Tomato Juice' },
        { id = 'pineapple_juice', label = 'Pineapple Juice' },
        { id = 'lemonade_juice', label = 'Lemonade' },
        { id = 'cranberry_juice', label = 'Cranberry Juice' },
        { id = 'carrot_juice', label = 'Carrot Juice' },
        { id = 'sprunk', label = 'Sprunk' },
        { id = 'ecola', label = 'eCola' },
        { id = 'sprunklight', label = 'Sprunk Light' },
        { id = 'ecolalight', label = 'eCola Light' },
        { id = 'bubbletea_strawberry', label = 'Strawberry Bubble Tea' },
        { id = 'bubbletea_cola', label = 'Cola Bubble Tea' },
        { id = 'bubbletea_green', label = 'Green Bubble Tea' },
        { id = 'bubbletea_caramel', label = 'Caramel Bubble Tea' },
        { id = 'bubbletea_milk', label = 'Milk Bubble Tea' }
    },
    Desserts = {
        { id = 'donut', label = 'Donut' },
        { id = 'chocolate_donut', label = 'Chocolate Donut' },
        { id = 'strawberry_donut', label = 'Strawberry Donut' },
        { id = 'lemon_donut', label = 'Lemon Donut' },
        { id = 'mint_donut', label = 'Mint Donut' },
        { id = 'cherry_donut', label = 'Cherry Donut' },
        { id = 'creme_donut', label = 'Creme Donut' },
        { id = 'blueberry_donut', label = 'Blueberry Donut' },
        { id = 'orange_macaroon', label = 'Orange Macaroon' },
        { id = 'strawberry_macaroon', label = 'Strawberry Macaroon' },
        { id = 'mint_macaroon', label = 'Mint Macaroon' },
        { id = 'blueberry_macaroon', label = 'Blueberry Macaroon' },
        { id = 'berry_muffin', label = 'Berry Muffin' },
        { id = 'mint_muffin', label = 'Mint Muffin' },
        { id = 'strawberry_muffin', label = 'Strawberry Muffin' },
        { id = 'orange_muffin', label = 'Orange Muffin' },
        { id = 'banana_muffin', label = 'Banana Muffin' },
        { id = 'chocolate_cheesecake', label = 'Chocolate Cheesecake' },
        { id = 'strawberry_cake', label = 'Strawberry Cake' },
        { id = 'bmochi', label = 'Blue Mochi' },
        { id = 'gmochi', label = 'Green Mochi' },
        { id = 'omochi', label = 'Orange Mochi' },
        { id = 'pmochi', label = 'Pink Mochi' },
        { id = 'berry_icecream', label = 'Berry Ice Cream' },
        { id = 'bubblegum_icecream', label = 'Bubblegum Ice Cream' },
        { id = 'caramel_icecream', label = 'Caramel Ice Cream' },
        { id = 'chocolate_icecream', label = 'Chocolate Ice Cream' },
        { id = 'chocolate_strawberry_icecream', label = 'Choco-Strawberry Ice Cream' },
        { id = 'mint_icecream', label = 'Mint Ice Cream' },
        { id = 'strawberry_icecream', label = 'Strawberry Ice Cream' },
        { id = 'strawberry_mint_icecream', label = 'Strawberry-Mint Ice Cream' },
        { id = 'strawberry_vanilla_icecream', label = 'Strawberry-Vanilla Ice Cream' },
        { id = 'vanilla_icecream', label = 'Vanilla Ice Cream' },
        { id = 'vanilla_berry_icecream', label = 'Vanilla-Berry Ice Cream' },
        { id = 'vanilla_mint_icecream', label = 'Vanilla-Mint Ice Cream' }
    },
    Snacks = {
        { id = 'fries', label = 'Fries' },
        { id = 'frenchfries', label = 'French Fries' },
        { id = 'serratedfrenchfries', label = 'Serrated Fries' },
        { id = 'tomato_soup', label = 'Tomato Soup' },
        { id = 'pumpkin_soup', label = 'Pumpkin Soup' },
        { id = 'miso', label = 'Miso Soup' },
        { id = 'vegetable_ramen', label = 'Vegetable Ramen' },
        { id = 'ramen', label = 'Beef Ramen' }
    },
    Pizzas = {
        { id = 'margaritapizza', label = 'Margarita Pizza' },
        { id = 'mushroompizza', label = 'Mushroom Pizza' },
        { id = 'chickenpizza', label = 'Chicken Pizza' },
        { id = 'tunapizza', label = 'Tuna Pizza' },
        { id = 'sausagepizza', label = 'Sausage Pizza' },
        { id = 'uwupizza', label = 'Uwu Pizza' },
        { id = 'cooked_frozen_pizza', label = 'Hot Pizza' },
    },
    Sushis = {
        { id = 'avosushi', label = 'Avocado Sushi' },
        { id = 'tonsushi', label = 'Tuna Sushi' }
    },
    Coffees = {
        { id = 'coffee', label = 'Coffee' },
        { id = 'coffee_1x', label = 'Small Coffee' },
        { id = 'coffee_2x', label = 'Medium Coffee' },
        { id = 'coffee_3x', label = 'Large Coffee' },
        { id = 'mocha', label = 'Mocha' },
        { id = 'latte', label = 'Latte' },
        { id = 'latte_macchiato', label = 'Latte Macchiato' },
        { id = 'cappuccino', label = 'Cappuccino' },
        { id = 'nekolatte', label = 'Neko Latte' }
    }
}

-- ─── Recipe Presets ────────────────────────────────────────────────────────
Config.RecipePresets = {
    -- ==========================================
    -- 🍔 1. BURGER SHOT (18 Tarif)
    -- ==========================================
    burger_shot = {
        label = "Burger Shot",
        description = "template_burger_shot_desc",
        icon = "ph ph-hamburger",
        recipes = {
            -- Ana Yemekler (Burgerler)
            {
                label = "Classic Burger", category = "Mains", station = "Grill", cookTime = 12, price = 25,
                outputItem = "burger", image = "burger.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 40, thirst = -5, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "burger_bun", name = "burger_bun", label = "Burger Bun", image = "burger_bun.webp", cost = 5 }, amount = 1 },
                    { item = { id = "cooked_patty", name = "cooked_patty", label = "Patty", image = "cooked_patty.webp", cost = 10 }, amount = 1 },
                    { item = { id = "cheese", name = "cheese", label = "Cheese", image = "cheese.webp", cost = 4 }, amount = 1 },
                    { item = { id = "lettuce", name = "lettuce", label = "Lettuce", image = "lettuce.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Double Bleeder (2x)", category = "Mains", station = "Grill", cookTime = 15, price = 40,
                outputItem = "burger_2x", image = "burger_2x.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 60, thirst = -10, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "burger_bun", name = "burger_bun", label = "Burger Bun", image = "burger_bun.webp", cost = 5 }, amount = 1 },
                    { item = { id = "cooked_patty", name = "cooked_patty", label = "Patty", image = "cooked_patty.webp", cost = 10 }, amount = 2 },
                    { item = { id = "cheese", name = "cheese", label = "Cheese", image = "cheese.webp", cost = 4 }, amount = 2 }
                }
            },
            {
                label = "Triple Monster (3x)", category = "Mains", station = "Grill", cookTime = 18, price = 55,
                outputItem = "burger_3x", image = "burger_3x.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 80, thirst = -15, stamina = 20, armor = 0 },
                ingredients = {
                    { item = { id = "burger_bun", name = "burger_bun", label = "Burger Bun", image = "burger_bun.webp", cost = 5 }, amount = 1 },
                    { item = { id = "cooked_patty", name = "cooked_patty", label = "Patty", image = "cooked_patty.webp", cost = 10 }, amount = 3 },
                    { item = { id = "cheese", name = "cheese", label = "Cheese", image = "cheese.webp", cost = 4 }, amount = 3 }
                }
            },
            {
                label = "Heartstopper (4x)", category = "Mains", station = "Grill", cookTime = 22, price = 75,
                outputItem = "burger_4x", image = "burger_4x.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 100, thirst = -20, stamina = 25, armor = 0 },
                ingredients = {
                    { item = { id = "burger_bun", name = "burger_bun", label = "Burger Bun", image = "burger_bun.webp", cost = 5 }, amount = 1 },
                    { item = { id = "cooked_patty", name = "cooked_patty", label = "Patty", image = "cooked_patty.webp", cost = 10 }, amount = 4 },
                    { item = { id = "cheese", name = "cheese", label = "Cheese", image = "cheese.webp", cost = 4 }, amount = 4 }
                }
            },
            {
                label = "Chicken Burger", category = "Mains", station = "Grill", cookTime = 12, price = 22,
                outputItem = "chickenburger", image = "chickenburger.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 45, thirst = -5, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "burger_bun", name = "burger_bun", label = "Burger Bun", image = "burger_bun.webp", cost = 5 }, amount = 1 },
                    { item = { id = "chicken", name = "chicken", label = "Chicken", image = "chicken.webp", cost = 3 }, amount = 1 },
                    { item = { id = "mayo", name = "mayo", label = "Mayo", image = "mayo.webp", cost = 2 }, amount = 1 },
                    { item = { id = "lettuce", name = "lettuce", label = "Lettuce", image = "lettuce.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Club Sandwich", category = "Mains", station = "Prep", cookTime = 10, price = 18,
                outputItem = "sandwich", image = "sandwich.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 35, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "sandwichbread", name = "sandwichbread", label = "Bread", image = "sandwichbread.webp", cost = 2 }, amount = 1 },
                    { item = { id = "chicken", name = "chicken", label = "Chicken", image = "chicken.webp", cost = 3 }, amount = 1 },
                    { item = { id = "cheese", name = "cheese", label = "Cheese", image = "cheese.webp", cost = 4 }, amount = 1 }
                }
            },
            -- Snacks
            {
                label = "French Fries", category = "Snacks", station = "Fryer", cookTime = 8, price = 14,
                outputItem = "frenchfries", image = "frenchfries.webp", inStock = true, whitelisted = false,
                fryerModifier = true,
                buffs = { hunger = 20, thirst = -5, stamina = 5, armor = 0 },
                ingredients = {
                    { item = { id = "raw_potato", name = "raw_potato", label = "Potato", image = "potato.webp", cost = 3 }, amount = 1 },
                    { item = { id = "salt", name = "salt", label = "Salt", image = "salt.webp", cost = 1 }, amount = 1 },
                }
            },
            {
                label = "Serrated Fries", category = "Snacks", station = "Fryer", cookTime = 10, price = 16,
                outputItem = "serratedfrenchfries", image = "serratedfrenchfries.webp", inStock = true, whitelisted = false,
                fryerModifier = true,
                buffs = { hunger = 25, thirst = -5, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "raw_potato", name = "raw_potato", label = "Potato", image = "potato.webp", cost = 3 }, amount = 1 },
                    { item = { id = "spice", name = "spice", label = "Spice", image = "spice.webp", cost = 1 }, amount = 1 },
                }
            },
            {
                label = "Spicy French Fries", category = "Snacks", station = "Fryer", cookTime = 10, price = 15,
                outputItem = "serratedfrenchfries", image = "serratedfrenchfries.webp", inStock = true, whitelisted = false,
                fryerModifier = true,
                buffs = { hunger = 25, thirst = -5, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "raw_potato", name = "raw_potato", label = "Potato", image = "potato.webp", cost = 3 }, amount = 1 },
                    { item = { id = "spice", name = "spice", label = "Spice", image = "spice.webp", cost = 1 }, amount = 1 },
                }
            },
            {
                label = "Fried Onion Rings", category = "Snacks", station = "Fryer", cookTime = 10, price = 15,
                outputItem = "fried_onion_rings", image = "onion.webp", inStock = true, whitelisted = false,
                fryerModifier = true,
                buffs = { hunger = 22, thirst = -5, stamina = 5, armor = 0 },
                ingredients = {
                    { item = { id = "onion_rings", name = "onion_rings", label = "Onion Rings", image = "onion_rings.webp", cost = 3 }, amount = 1 }
                }
            },
            -- Drinks
            {
                label = "eCola", category = "Drinks", station = "Drinks", cookTime = 4, price = 10,
                outputItem = "ecola", image = "ecola.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 35, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "cola_syrup", name = "cola_syrup", label = "Cola Syrup", image = "cola_syrup.webp", cost = 15 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "eCola Light", category = "Drinks", station = "Drinks", cookTime = 4, price = 10,
                outputItem = "ecolalight", image = "ecolalight.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 35, stamina = 5, armor = 0 },
                ingredients = {
                    { item = { id = "cola_syrup", name = "cola_syrup", label = "Cola Syrup", image = "cola_syrup.webp", cost = 15 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Sprunk", category = "Drinks", station = "Drinks", cookTime = 4, price = 10,
                outputItem = "sprunk", image = "sprunk.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 35, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "sprite_syrup", name = "sprite_syrup", label = "Sprite Syrup", image = "sprite_syrup.webp", cost = 15 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Sprunk Light", category = "Drinks", station = "Drinks", cookTime = 4, price = 10,
                outputItem = "sprunklight", image = "sprunklight.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 35, stamina = 5, armor = 0 },
                ingredients = {
                    { item = { id = "sprite_syrup", name = "sprite_syrup", label = "Sprite Syrup", image = "sprite_syrup.webp", cost = 15 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Fountain Cola", category = "Drinks", station = "Drinks", cookTime = 4, price = 8,
                outputItem = "cola", image = "cola.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 25, stamina = 5, armor = 0 },
                ingredients = {
                    { item = { id = "soda_syrup", name = "soda_syrup", label = "Soda Syrup", image = "soda_syrup.webp", cost = 3 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Fountain Fanta", category = "Drinks", station = "Drinks", cookTime = 4, price = 8,
                outputItem = "fanta", image = "fanta.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 25, stamina = 5, armor = 0 },
                ingredients = {
                    { item = { id = "orange_syrup", name = "orange_syrup", label = "Orange Syrup", image = "orange_syrup.webp", cost = 15 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Fountain Sprite", category = "Drinks", station = "Drinks", cookTime = 4, price = 8,
                outputItem = "sprite", image = "sprite.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 25, stamina = 5, armor = 0 },
                ingredients = {
                    { item = { id = "sprite_syrup", name = "sprite_syrup", label = "Sprite Syrup", image = "sprite_syrup.webp", cost = 15 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Fountain Dr. Pepper", category = "Drinks", station = "Drinks", cookTime = 4, price = 8,
                outputItem = "drpepper", image = "drpepper.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 25, stamina = 5, armor = 0 },
                ingredients = {
                    { item = { id = "drpepper_syrup", name = "drpepper_syrup", label = "Dr. Pepper Syrup", image = "drpepper_syrup.webp", cost = 15 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Bottled Water", category = "Drinks", station = "Drinks", cookTime = 2, price = 4,
                outputItem = "water_bottle", image = "water_bottle.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 40, stamina = 0, armor = 0 },
                ingredients = {
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            }
        }
    },

    -- ==========================================
    -- 🍕 2. PIZZERIA (18 Çeşit)
    -- ==========================================
    pizzeria = {
        label = "Pizzeria",
        description = "template_pizzeria_desc",
        icon = "ph ph-pizza",
        recipes = {
            -- Pizzalar
            {
                label = "Margarita Pizza", category = "Pizzas", station = "Pizza Oven", cookTime = 20, price = 25,
                outputItem = "pizza_margarita", image = "pizza_margarita.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 0, stamina = 0, armor = 0 }, -- No buffs, it spawns a box
                ingredients = {
                    { item = { id = "pizza_dough", name = "pizza_dough", label = "Pizza Dough", image = "pizza_dough.webp", cost = 2 }, amount = 1 },
                    { item = { id = "pizza_sauce", name = "pizza_sauce", label = "Pizza Sauce", image = "pizza_sauce.webp", cost = 2 }, amount = 1 },
                    { item = { id = "mozzarella", name = "mozzarella", label = "Mozzarella", image = "mozzarella.webp", cost = 3 }, amount = 2 }
                }
            },
            {
                label = "Mushroom Pizza", category = "Pizzas", station = "Pizza Oven", cookTime = 22, price = 28,
                outputItem = "pizza_mushroom", image = "pizza_mushroom.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 0, stamina = 0, armor = 0 },
                ingredients = {
                    { item = { id = "pizza_dough", name = "pizza_dough", label = "Pizza Dough", image = "pizza_dough.webp", cost = 2 }, amount = 1 },
                    { item = { id = "pizza_sauce", name = "pizza_sauce", label = "Pizza Sauce", image = "pizza_sauce.webp", cost = 2 }, amount = 1 },
                    { item = { id = "mozzarella", name = "mozzarella", label = "Mozzarella", image = "mozzarella.webp", cost = 3 }, amount = 1 },
                    { item = { id = "mushroom", name = "mushroom", label = "Mushroom", image = "mushroom.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Sausage Pizza", category = "Pizzas", station = "Pizza Oven", cookTime = 22, price = 32,
                outputItem = "pizza_sausage", image = "pizza_sausage.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 0, stamina = 0, armor = 0 },
                ingredients = {
                    { item = { id = "pizza_dough", name = "pizza_dough", label = "Pizza Dough", image = "pizza_dough.webp", cost = 2 }, amount = 1 },
                    { item = { id = "pizza_sauce", name = "pizza_sauce", label = "Pizza Sauce", image = "pizza_sauce.webp", cost = 2 }, amount = 1 },
                    { item = { id = "mozzarella", name = "mozzarella", label = "Mozzarella", image = "mozzarella.webp", cost = 3 }, amount = 1 },
                    { item = { id = "sausage", name = "sausage", label = "Sausage", image = "sausage.webp", cost = 2 }, amount = 2 }
                }
            },
            {
                label = "UwU Hawaiian Pizza", category = "Pizzas", station = "Prep", cookTime = 25, price = 35,
                outputItem = "uwupizza", image = "uwupizza.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 70, thirst = -5, stamina = 20, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "cheese", name = "cheese", label = "Cheese", image = "cheese.webp", cost = 4 }, amount = 2 },
                    { item = { id = "pineapple", name = "pineapple", label = "Pineapple", image = "pineapple.webp", cost = 3 }, amount = 1 },
                    { item = { id = "chicken", name = "chicken", label = "Chicken", image = "chicken.webp", cost = 3 }, amount = 1 }
                }
            },
            {
                label = "Quick Frozen Pizza", category = "Mains", station = "Microwave", cookTime = 8, price = 16,
                outputItem = "cooked_frozen_pizza", image = "cooked_frozen_pizza.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 35, thirst = -5, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "frozen_pizza", name = "frozen_pizza", label = "Frozen Pizza", image = "frozen_pizza.webp", cost = 8 }, amount = 1 }
                }
            },
            -- Fırın / Çorbalar
            {
                label = "Oven Baked Lasagna", category = "Mains", station = "Microwave", cookTime = 12, price = 22,
                outputItem = "cooked_lasagna", image = "cooked_lasagna.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 50, thirst = -5, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "frozen_lasagna", name = "frozen_lasagna", label = "Frozen Lasagna", image = "frozen_lasagna.webp", cost = 12 }, amount = 1 }
                }
            },
            {
                label = "Mac & Cheese", category = "Mains", station = "Microwave", cookTime = 10, price = 16,
                outputItem = "cooked_macncheese", image = "cooked_macncheese.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 40, thirst = -5, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "frozen_macncheese", name = "frozen_macncheese", label = "Frozen Mac N Cheese", image = "frozen_macncheese.webp", cost = 6 }, amount = 1 }
                }
            },
            {
                label = "Hot Tomato Soup", category = "Mains", station = "Prep", cookTime = 12, price = 15,
                outputItem = "tomato_soup", image = "tomato_soup.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 30, thirst = 25, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "tomato", name = "tomato", label = "Tomato", image = "tomato.webp", cost = 2 }, amount = 2 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 },
                    { item = { id = "spice", name = "spice", label = "Spice", image = "spice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Pumpkin Soup", category = "Mains", station = "Prep", cookTime = 12, price = 15,
                outputItem = "pumpkin_soup", image = "pumpkin_soup.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 35, thirst = 20, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "carrot", name = "carrot", label = "Carrot/Pumpkin", image = "carrot.webp", cost = 1 }, amount = 2 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 },
                    { item = { id = "spice", name = "spice", label = "Spice", image = "spice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Chocolate Cheesecake", category = "Desserts", station = "Prep", cookTime = 15, price = 18,
                outputItem = "chocolate_cheesecake", image = "chocolate_cheesecake.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 30, thirst = -5, stamina = 20, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "cheese", name = "cheese", label = "Cheese", image = "cheese.webp", cost = 4 }, amount = 1 },
                    { item = { id = "chocolate", name = "chocolate", label = "Chocolate", image = "chocolate.webp", cost = 2 }, amount = 1 }
                }
            },
            -- İçecekler
            {
                label = "Cold Cola", category = "Drinks", station = "Drinks", cookTime = 4, price = 8,
                outputItem = "cola", image = "cola.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 25, stamina = 5, armor = 0 },
                ingredients = {
                    { item = { id = "soda_syrup", name = "soda_syrup", label = "Soda Syrup", image = "soda_syrup.webp", cost = 3 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Cold Sprite", category = "Drinks", station = "Drinks", cookTime = 4, price = 8,
                outputItem = "sprite", image = "sprite.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 25, stamina = 5, armor = 0 },
                ingredients = {
                    { item = { id = "sprite_syrup", name = "sprite_syrup", label = "Sprite Syrup", image = "sprite_syrup.webp", cost = 15 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Cold Fanta", category = "Drinks", station = "Drinks", cookTime = 4, price = 8,
                outputItem = "fanta", image = "fanta.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 25, stamina = 5, armor = 0 },
                ingredients = {
                    { item = { id = "orange_syrup", name = "orange_syrup", label = "Orange Syrup", image = "orange_syrup.webp", cost = 15 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Espresso", category = "Drinks", station = "Drinks", cookTime = 5, price = 10,
                outputItem = "coffee_1x", image = "coffee_1x.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 20, stamina = 20, armor = 0 },
                ingredients = {
                    { item = { id = "espresso", name = "espresso", label = "Espresso", image = "espresso.webp", cost = 2 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Bottled Water", category = "Drinks", station = "Drinks", cookTime = 2, price = 4,
                outputItem = "water_bottle", image = "water_bottle.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 40, stamina = 0, armor = 0 },
                ingredients = {
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            }
        }
    },

    -- ==========================================
    -- 🌸 3. UWU CAFE (17 Çeşit)
    -- ==========================================
    uwu_cafe = {
        label = "UwU Cafe",
        description = "template_uwu_cafe_desc",
        icon = "ph ph-cat",
        recipes = {
            -- Boba Teas
            {
                label = "Strawberry Bubble Tea", category = "Drinks", station = "Drinks", cookTime = 10, price = 18,
                outputItem = "bubbletea_strawberry", image = "bubbletea_strawberry.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 10, thirst = 40, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "boba", name = "boba", label = "Boba", image = "boba.webp", cost = 2 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "strawberry", name = "strawberry", label = "Strawberry", image = "strawberry.webp", cost = 3 }, amount = 1 }
                }
            },
            {
                label = "Cola Bubble Tea", category = "Drinks", station = "Drinks", cookTime = 10, price = 16,
                outputItem = "bubbletea_cola", image = "bubbletea_cola.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 5, thirst = 40, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "boba", name = "boba", label = "Boba", image = "boba.webp", cost = 2 }, amount = 1 },
                    { item = { id = "cola_syrup", name = "cola_syrup", label = "Cola Syrup", image = "cola_syrup.webp", cost = 15 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Green Matcha Bubble Tea", category = "Drinks", station = "Drinks", cookTime = 10, price = 18,
                outputItem = "bubbletea_green", image = "bubbletea_green.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 5, thirst = 40, stamina = 20, armor = 0 },
                ingredients = {
                    { item = { id = "boba", name = "boba", label = "Boba", image = "boba.webp", cost = 2 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "mint", name = "mint", label = "Mint", image = "mint.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Caramel Bubble Tea", category = "Drinks", station = "Drinks", cookTime = 10, price = 18,
                outputItem = "bubbletea_caramel", image = "bubbletea_caramel.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 10, thirst = 40, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "boba", name = "boba", label = "Boba", image = "boba.webp", cost = 2 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "caramel", name = "caramel", label = "Caramel", image = "caramel.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Classic Milk Bubble Tea", category = "Drinks", station = "Drinks", cookTime = 10, price = 16,
                outputItem = "bubbletea_milk", image = "bubbletea_milk.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 10, thirst = 45, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "boba", name = "boba", label = "Boba", image = "boba.webp", cost = 2 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 2 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Neko Latte", category = "Coffees", station = "Drinks", cookTime = 10, price = 15,
                outputItem = "nekolatte", image = "nekolatte.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 5, thirst = 25, stamina = 20, armor = 0 },
                ingredients = {
                    { item = { id = "espresso", name = "espresso", label = "Espresso", image = "espresso.webp", cost = 2 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 }
                }
            },
            -- Mochiler
            {
                label = "Pink Mochi (Strawberry)", category = "Desserts", station = "Prep", cookTime = 8, price = 14,
                outputItem = "pmochi", image = "pmochi.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 20, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "rice", name = "rice", label = "Rice", image = "rice.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "strawberry", name = "strawberry", label = "Strawberry", image = "strawberry.webp", cost = 3 }, amount = 1 }
                }
            },
            {
                label = "Blue Mochi (Blueberry)", category = "Desserts", station = "Prep", cookTime = 8, price = 14,
                outputItem = "bmochi", image = "bmochi.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 20, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "rice", name = "rice", label = "Rice", image = "rice.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "blueberry", name = "blueberry", label = "Blueberry", image = "blueberry.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Green Mochi (Mint)", category = "Desserts", station = "Prep", cookTime = 8, price = 12,
                outputItem = "gmochi", image = "gmochi.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "rice", name = "rice", label = "Rice", image = "rice.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "mint", name = "mint", label = "Mint", image = "mint.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Orange Mochi", category = "Desserts", station = "Prep", cookTime = 8, price = 12,
                outputItem = "omochi", image = "omochi.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "rice", name = "rice", label = "Rice", image = "rice.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "orange", name = "orange", label = "Orange", image = "orange.webp", cost = 2 }, amount = 1 }
                }
            },
            -- Makaronlar
            {
                label = "Strawberry Macaroon", category = "Desserts", station = "Prep", cookTime = 10, price = 14,
                outputItem = "strawberry_macaroon", image = "strawberry_macaroon.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "strawberry", name = "strawberry", label = "Strawberry", image = "strawberry.webp", cost = 3 }, amount = 1 }
                }
            },
            {
                label = "Orange Macaroon", category = "Desserts", station = "Prep", cookTime = 10, price = 12,
                outputItem = "orange_macaroon", image = "orange_macaroon.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "orange", name = "orange", label = "Orange", image = "orange.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Mint Macaroon", category = "Desserts", station = "Prep", cookTime = 10, price = 10,
                outputItem = "mint_macaroon", image = "mint_macaroon.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "mint", name = "mint", label = "Mint", image = "mint.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Blueberry Macaroon", category = "Desserts", station = "Prep", cookTime = 10, price = 12,
                outputItem = "blueberry_macaroon", image = "blueberry_macaroon.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "blueberry", name = "blueberry", label = "Blueberry", image = "blueberry.webp", cost = 2 }, amount = 1 }
                }
            },
            -- Pasta & Pizza
            {
                label = "Strawberry Cake", category = "Desserts", station = "Prep", cookTime = 15, price = 22,
                outputItem = "strawberry_cake", image = "strawberry_cake.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 30, thirst = -5, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "strawberry", name = "strawberry", label = "Strawberry", image = "strawberry.webp", cost = 3 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "UwU Kawaii Pizza", category = "Pizzas", station = "Prep", cookTime = 25, price = 32,
                outputItem = "uwupizza", image = "uwupizza.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 65, thirst = -5, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "cheese", name = "cheese", label = "Cheese", image = "cheese.webp", cost = 4 }, amount = 2 },
                    { item = { id = "pineapple", name = "pineapple", label = "Pineapple", image = "pineapple.webp", cost = 3 }, amount = 1 }
                }
            },
            {
                label = "Bottled Water", category = "Drinks", station = "Drinks", cookTime = 2, price = 4,
                outputItem = "water_bottle", image = "water_bottle.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 40, stamina = 0, armor = 0 },
                ingredients = {
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            }
        }
    },

    -- ==========================================
    -- ☕ 4. COFFEE SHOP (23 Çeşit)
    -- ==========================================
    coffee_shop = {
        label = "Coffee Shop",
        description = "template_coffee_shop_desc",
        icon = "ph ph-coffee",
        recipes = {
            -- Kahveler
            {
                label = "Filter Coffee", category = "Coffees", station = "Drinks", cookTime = 5, price = 6,
                outputItem = "coffee", image = "coffee.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 25, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "rawcoffee", name = "rawcoffee", label = "Raw Coffee", image = "rawcoffee.webp", cost = 1 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Espresso Shot", category = "Coffees", station = "Drinks", cookTime = 5, price = 8,
                outputItem = "coffee_1x", image = "coffee_1x.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 20, stamina = 20, armor = 0 },
                ingredients = {
                    { item = { id = "espresso", name = "espresso", label = "Espresso", image = "espresso.webp", cost = 2 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Double Espresso", category = "Coffees", station = "Drinks", cookTime = 7, price = 12,
                outputItem = "coffee_2x", image = "coffee_2x.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 20, stamina = 30, armor = 0 },
                ingredients = {
                    { item = { id = "espresso", name = "espresso", label = "Espresso", image = "espresso.webp", cost = 2 }, amount = 2 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Triple Americano", category = "Coffees", station = "Drinks", cookTime = 8, price = 15,
                outputItem = "coffee_3x", image = "coffee_3x.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 25, stamina = 40, armor = 0 },
                ingredients = {
                    { item = { id = "espresso", name = "espresso", label = "Espresso", image = "espresso.webp", cost = 2 }, amount = 3 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 2 }
                }
            },
            {
                label = "Mocha", category = "Coffees", station = "Drinks", cookTime = 10, price = 14,
                outputItem = "mocha", image = "mocha.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 5, thirst = 30, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "espresso", name = "espresso", label = "Espresso", image = "espresso.webp", cost = 2 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "chocolate", name = "chocolate", label = "Chocolate", image = "chocolate.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Latte", category = "Coffees", station = "Drinks", cookTime = 8, price = 12,
                outputItem = "latte", image = "latte.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 5, thirst = 30, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "espresso", name = "espresso", label = "Espresso", image = "espresso.webp", cost = 2 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 2 }
                }
            },
            {
                label = "Latte Macchiato", category = "Coffees", station = "Drinks", cookTime = 10, price = 16,
                outputItem = "latte_macchiato", image = "latte_macchiato.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 5, thirst = 30, stamina = 20, armor = 0 },
                ingredients = {
                    { item = { id = "espresso", name = "espresso", label = "Espresso", image = "espresso.webp", cost = 2 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 2 },
                    { item = { id = "caramel", name = "caramel", label = "Caramel", image = "caramel.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Cappuccino", category = "Coffees", station = "Drinks", cookTime = 8, price = 12,
                outputItem = "cappuccino", image = "cappuccino.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 25, stamina = 20, armor = 0 },
                ingredients = {
                    { item = { id = "espresso", name = "espresso", label = "Espresso", image = "espresso.webp", cost = 2 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 }
                }
            },
            -- Donutlar
            {
                label = "Chocolate Donut", category = "Desserts", station = "Prep", cookTime = 10, price = 10,
                outputItem = "chocolate_donut", image = "chocolate_donut.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 20, thirst = -5, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "chocolate", name = "chocolate", label = "Chocolate", image = "chocolate.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Strawberry Donut", category = "Desserts", station = "Prep", cookTime = 10, price = 12,
                outputItem = "strawberry_donut", image = "strawberry_donut.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 20, thirst = -5, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "strawberry", name = "strawberry", label = "Strawberry", image = "strawberry.webp", cost = 3 }, amount = 1 }
                }
            },
            {
                label = "Lemon Donut", category = "Desserts", station = "Prep", cookTime = 10, price = 8,
                outputItem = "lemon_donut", image = "lemon_donut.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = -5, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "lemon", name = "lemon", label = "Lemon", image = "lemon.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Mint Donut", category = "Desserts", station = "Prep", cookTime = 10, price = 8,
                outputItem = "mint_donut", image = "mint_donut.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 0, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "mint", name = "mint", label = "Mint", image = "mint.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Cherry Donut", category = "Desserts", station = "Prep", cookTime = 10, price = 10,
                outputItem = "cherry_donut", image = "cherry_donut.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 20, thirst = -5, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "cherry", name = "cherry", label = "Cherry", image = "cherry.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Creme Donut", category = "Desserts", station = "Prep", cookTime = 10, price = 10,
                outputItem = "creme_donut", image = "creme_donut.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 25, thirst = -5, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Blueberry Donut", category = "Desserts", station = "Prep", cookTime = 10, price = 10,
                outputItem = "blueberry_donut", image = "blueberry_donut.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 20, thirst = -5, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "blueberry", name = "blueberry", label = "Blueberry", image = "blueberry.webp", cost = 2 }, amount = 1 }
                }
            },
            -- Muffin & Pasta & Yemek
            {
                label = "Berry Muffin", category = "Desserts", station = "Prep", cookTime = 12, price = 15,
                outputItem = "berry_muffin", image = "berry_muffin.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 25, thirst = -5, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "blueberry", name = "blueberry", label = "Blueberry", image = "blueberry.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Mint Muffin", category = "Desserts", station = "Prep", cookTime = 12, price = 12,
                outputItem = "mint_muffin", image = "mint_muffin.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 25, thirst = -5, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "mint", name = "mint", label = "Mint", image = "mint.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Strawberry Muffin", category = "Desserts", station = "Prep", cookTime = 12, price = 15,
                outputItem = "strawberry_muffin", image = "strawberry_muffin.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 25, thirst = -5, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "strawberry", name = "strawberry", label = "Strawberry", image = "strawberry.webp", cost = 3 }, amount = 1 }
                }
            },
            {
                label = "Orange Muffin", category = "Desserts", station = "Prep", cookTime = 12, price = 14,
                outputItem = "orange_muffin", image = "orange_muffin.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 25, thirst = -5, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "orange", name = "orange", label = "Orange", image = "orange.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Banana Muffin", category = "Desserts", station = "Prep", cookTime = 12, price = 14,
                outputItem = "banana_muffin", image = "banana_muffin.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 25, thirst = -5, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "banana", name = "banana", label = "Banana", image = "banana.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Chocolate Cheesecake", category = "Desserts", station = "Prep", cookTime = 15, price = 20,
                outputItem = "chocolate_cheesecake", image = "chocolate_cheesecake.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 35, thirst = -5, stamina = 20, armor = 0 },
                ingredients = {
                    { item = { id = "flour", name = "flour", label = "Flour", image = "flour.webp", cost = 1 }, amount = 1 },
                    { item = { id = "cheese", name = "cheese", label = "Cheese", image = "cheese.webp", cost = 4 }, amount = 1 },
                    { item = { id = "chocolate", name = "chocolate", label = "Chocolate", image = "chocolate.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Club Sandwich", category = "Mains", station = "Prep", cookTime = 10, price = 18,
                outputItem = "sandwich", image = "sandwich.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 40, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "sandwichbread", name = "sandwichbread", label = "Bread", image = "sandwichbread.webp", cost = 2 }, amount = 1 },
                    { item = { id = "chicken", name = "chicken", label = "Chicken", image = "chicken.webp", cost = 3 }, amount = 1 },
                    { item = { id = "cheese", name = "cheese", label = "Cheese", image = "cheese.webp", cost = 4 }, amount = 1 },
                    { item = { id = "lettuce", name = "lettuce", label = "Lettuce", image = "lettuce.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Bottled Water", category = "Drinks", station = "Drinks", cookTime = 2, price = 4,
                outputItem = "water_bottle", image = "water_bottle.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 40, stamina = 0, armor = 0 },
                ingredients = {
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            }
        }
    },

    -- ==========================================
    -- 🌮 5. TACO STAND (16 Çeşit)
    -- ==========================================
    taco_stand = {
        label = "Taco Farmer",
        description = "template_taco_stand_desc",
        icon = "ph ph-taco",
        recipes = {
            -- Yemekler
            {
                label = "Beef Taco", category = "Mains", station = "Prep", cookTime = 12, price = 25,
                outputItem = "beeftaco", image = "beeftaco.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 45, thirst = -5, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "tortilla", name = "tortilla", label = "Tortilla", image = "tortilla.webp", cost = 2 }, amount = 1 },
                    { item = { id = "raw_meat", name = "raw_meat", label = "Meat", image = "raw_meat.webp", cost = 10 }, amount = 1 },
                    { item = { id = "tacosauce", name = "tacosauce", label = "Taco Sauce", image = "tacosauce.webp", cost = 2 }, amount = 1 },
                    { item = { id = "lettuce", name = "lettuce", label = "Lettuce", image = "lettuce.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Chicken Taco", category = "Mains", station = "Prep", cookTime = 12, price = 18,
                outputItem = "chickentaco", image = "chickentaco.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 40, thirst = -5, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "tortilla", name = "tortilla", label = "Tortilla", image = "tortilla.webp", cost = 2 }, amount = 1 },
                    { item = { id = "chicken", name = "chicken", label = "Chicken", image = "chicken.webp", cost = 3 }, amount = 1 },
                    { item = { id = "tacosauce", name = "tacosauce", label = "Taco Sauce", image = "tacosauce.webp", cost = 2 }, amount = 1 },
                    { item = { id = "tomato", name = "tomato", label = "Tomato", image = "tomato.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Quesadilla", category = "Mains", station = "Grill", cookTime = 15, price = 25,
                outputItem = "quesadilla", image = "quesadilla.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 50, thirst = -5, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "tortilla", name = "tortilla", label = "Tortilla", image = "tortilla.webp", cost = 2 }, amount = 2 },
                    { item = { id = "chicken", name = "chicken", label = "Chicken", image = "chicken.webp", cost = 3 }, amount = 1 },
                    { item = { id = "cheddarcheese", name = "cheddarcheese", label = "Cheddar", image = "cheddarcheese.webp", cost = 3 }, amount = 1 },
                    { item = { id = "guacamolesauce", name = "guacamolesauce", label = "Guac", image = "guacamolesauce.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Mexican Sandwich", category = "Mains", station = "Prep", cookTime = 12, price = 22,
                outputItem = "sandwich", image = "sandwich.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 40, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "sandwichbread", name = "sandwichbread", label = "Bread", image = "sandwichbread.webp", cost = 2 }, amount = 1 },
                    { item = { id = "raw_meat", name = "raw_meat", label = "Beef", image = "raw_meat.webp", cost = 10 }, amount = 1 },
                    { item = { id = "tacosauce", name = "tacosauce", label = "Taco Sauce", image = "tacosauce.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Grilled Sausage", category = "Mains", station = "Grill", cookTime = 10, price = 10,
                outputItem = "cooked_sausage", image = "sausage.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 35, thirst = -5, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "raw_sausage", name = "raw_sausage", label = "Raw Sausage", image = "raw_sausage.webp", cost = 2 }, amount = 1 },
                    { item = { id = "spice", name = "spice", label = "Spice", image = "spice.webp", cost = 1 }, amount = 1 }
                }
            },
            -- Atıştırmalık & Çorbalar

            {
                label = "Onion Rings", category = "Snacks", station = "Fryer", cookTime = 12, price = 14,
                outputItem = "fried_onion_rings", image = "onion.webp", inStock = true, whitelisted = false,
                fryerModifier = true,
                buffs = { hunger = 20, thirst = -5, stamina = 5, armor = 0 },
                ingredients = {
                    { item = { id = "onion_rings", name = "onion_rings", label = "Raw Onion Rings", image = "onion_rings.webp", cost = 3 }, amount = 1 }
                }
            },
            {
                label = "Salsa Tomato Soup", category = "Mains", station = "Prep", cookTime = 15, price = 14,
                outputItem = "tomato_soup", image = "tomato_soup.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 30, thirst = 20, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "tomato", name = "tomato", label = "Tomato", image = "tomato.webp", cost = 2 }, amount = 2 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 },
                    { item = { id = "spice", name = "spice", label = "Spice", image = "spice.webp", cost = 1 }, amount = 1 }
                }
            },
            -- İçecekler (Meyve Suları ve Soda)
            {
                label = "Fresh Orange Juice", category = "Drinks", station = "Drinks", cookTime = 8, price = 12,
                outputItem = "orange_juice", image = "orange_juice.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 5, thirst = 45, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "orange", name = "orange", label = "Orange", image = "orange.webp", cost = 2 }, amount = 2 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Watermelon Cooler", category = "Drinks", station = "Drinks", cookTime = 8, price = 14,
                outputItem = "watermelon_juice", image = "watermelon_juice.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 10, thirst = 50, stamina = 20, armor = 0 },
                ingredients = {
                    { item = { id = "watermelon", name = "watermelon", label = "Watermelon", image = "watermelon.webp", cost = 3 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Spicy Tomato Juice", category = "Drinks", station = "Drinks", cookTime = 8, price = 10,
                outputItem = "tomato_juice", image = "tomato_juice.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 10, thirst = 35, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "tomato", name = "tomato", label = "Tomato", image = "tomato.webp", cost = 2 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 },
                    { item = { id = "spice", name = "spice", label = "Spice", image = "spice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Pineapple Splash", category = "Drinks", station = "Drinks", cookTime = 8, price = 12,
                outputItem = "pineapple_juice", image = "pineapple_juice.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 5, thirst = 45, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "pineapple", name = "pineapple", label = "Pineapple", image = "pineapple.webp", cost = 3 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Fresh Lemonade", category = "Drinks", station = "Drinks", cookTime = 8, price = 10,
                outputItem = "lemonade_juice", image = "lemonade_juice.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 5, thirst = 45, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "lemon", name = "lemon", label = "Lemon", image = "lemon.webp", cost = 1 }, amount = 2 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Cola", category = "Drinks", station = "Drinks", cookTime = 4, price = 8,
                outputItem = "cola", image = "cola.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 25, stamina = 5, armor = 0 },
                ingredients = {
                    { item = { id = "cola_syrup", name = "cola_syrup", label = "Cola Syrup", image = "cola_syrup.webp", cost = 15 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Sprite", category = "Drinks", station = "Drinks", cookTime = 4, price = 8,
                outputItem = "sprite", image = "sprite.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 25, stamina = 5, armor = 0 },
                ingredients = {
                    { item = { id = "sprite_syrup", name = "sprite_syrup", label = "Sprite Syrup", image = "sprite_syrup.webp", cost = 15 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Bottled Water", category = "Drinks", station = "Drinks", cookTime = 2, price = 4,
                outputItem = "water_bottle", image = "water_bottle.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 40, stamina = 0, armor = 0 },
                ingredients = {
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            }
        }
    },

    -- ==========================================
    -- 🍣 6. KOI SUSHI & NOODLE BAR (16 Çeşit)
    -- ==========================================
    sushi_bar = {
        label = "Koi Sushi & Noodle",
        description = "template_sushi_bar_desc",
        icon = "ph ph-bowl-food",
        recipes = {
            -- Sushiler & Noodle
            {
                label = "Tuna Sushi (Maki)", category = "Sushis", station = "Prep", cookTime = 15, price = 22,
                outputItem = "tonsushi", image = "tonsushi.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 35, thirst = 0, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "rice", name = "rice", label = "Rice", image = "rice.webp", cost = 1 }, amount = 1 },
                    { item = { id = "nori", name = "nori", label = "Nori", image = "nori.webp", cost = 2 }, amount = 1 },
                    { item = { id = "tuna", name = "tuna", label = "Tuna", image = "tuna.webp", cost = 3 }, amount = 1 },
                    { item = { id = "cucumber", name = "cucumber", label = "Cucumber", image = "cucumber.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Avocado Sushi (Vegan)", category = "Sushis", station = "Prep", cookTime = 15, price = 18,
                outputItem = "avosushi", image = "avosushi.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 30, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "rice", name = "rice", label = "Rice", image = "rice.webp", cost = 1 }, amount = 1 },
                    { item = { id = "nori", name = "nori", label = "Nori", image = "nori.webp", cost = 2 }, amount = 1 },
                    { item = { id = "avokado", name = "avokado", label = "Avocado", image = "avokado.webp", cost = 3 }, amount = 1 }
                }
            },
            {
                label = "Beef Ramen", category = "Mains", station = "Prep", cookTime = 20, price = 30,
                outputItem = "ramen", image = "ramen.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 65, thirst = 20, stamina = 20, armor = 0 },
                ingredients = {
                    { item = { id = "noodles", name = "noodles", label = "Noodles", image = "noodles.webp", cost = 2 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 },
                    { item = { id = "raw_meat", name = "raw_meat", label = "Meat", image = "raw_meat.webp", cost = 10 }, amount = 1 },
                    { item = { id = "egg", name = "egg", label = "Egg", image = "egg.webp", cost = 1 }, amount = 1 },
                    { item = { id = "spice", name = "spice", label = "Spice", image = "spice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Vegetable Ramen", category = "Mains", station = "Prep", cookTime = 18, price = 22,
                outputItem = "vegetable_ramen", image = "vegetable_ramen.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 50, thirst = 15, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "noodles", name = "noodles", label = "Noodles", image = "noodles.webp", cost = 2 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 },
                    { item = { id = "carrot", name = "carrot", label = "Carrot", image = "carrot.webp", cost = 1 }, amount = 1 },
                    { item = { id = "tofu", name = "tofu", label = "Tofu", image = "tofu.webp", cost = 2 }, amount = 1 },
                    { item = { id = "spice", name = "spice", label = "Spice", image = "spice.webp", cost = 1 }, amount = 1 }
                }
            },
            -- Çorbalar
            {
                label = "Miso Soup", category = "Mains", station = "Prep", cookTime = 12, price = 14,
                outputItem = "miso", image = "miso.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 25, thirst = 25, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "tofu", name = "tofu", label = "Tofu", image = "tofu.webp", cost = 2 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 },
                    { item = { id = "nori", name = "nori", label = "Nori", image = "nori.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Tomato Soup", category = "Mains", station = "Prep", cookTime = 12, price = 12,
                outputItem = "tomato_soup", image = "tomato_soup.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 30, thirst = 20, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "tomato", name = "tomato", label = "Tomato", image = "tomato.webp", cost = 2 }, amount = 2 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Pumpkin Soup", category = "Mains", station = "Prep", cookTime = 12, price = 12,
                outputItem = "pumpkin_soup", image = "pumpkin_soup.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 35, thirst = 20, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "carrot", name = "carrot", label = "Carrot", image = "carrot.webp", cost = 1 }, amount = 2 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            -- Mochiler
            {
                label = "Pink Mochi (Strawberry)", category = "Desserts", station = "Prep", cookTime = 10, price = 12,
                outputItem = "pmochi", image = "pmochi.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "rice", name = "rice", label = "Rice", image = "rice.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "strawberry", name = "strawberry", label = "Strawberry", image = "strawberry.webp", cost = 3 }, amount = 1 }
                }
            },
            {
                label = "Blue Mochi (Blueberry)", category = "Desserts", station = "Prep", cookTime = 10, price = 12,
                outputItem = "bmochi", image = "bmochi.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "rice", name = "rice", label = "Rice", image = "rice.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "blueberry", name = "blueberry", label = "Blueberry", image = "blueberry.webp", cost = 2 }, amount = 1 }
                }
            },
            {
                label = "Green Mochi (Matcha)", category = "Desserts", station = "Prep", cookTime = 10, price = 10,
                outputItem = "gmochi", image = "gmochi.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "rice", name = "rice", label = "Rice", image = "rice.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "mint", name = "mint", label = "Mint", image = "mint.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Orange Mochi", category = "Desserts", station = "Prep", cookTime = 10, price = 12,
                outputItem = "omochi", image = "omochi.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 0, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "rice", name = "rice", label = "Rice", image = "rice.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "orange", name = "orange", label = "Orange", image = "orange.webp", cost = 2 }, amount = 1 }
                }
            },
            -- İçecekler
            {
                label = "Matcha Green Tea", category = "Drinks", station = "Drinks", cookTime = 10, price = 15,
                outputItem = "bubbletea_green", image = "bubbletea_green.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 10, thirst = 35, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "boba", name = "boba", label = "Boba", image = "boba.webp", cost = 2 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "mint", name = "mint", label = "Mint", image = "mint.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Classic Milk Tea", category = "Drinks", station = "Drinks", cookTime = 10, price = 12,
                outputItem = "bubbletea_milk", image = "bubbletea_milk.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 10, thirst = 35, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "boba", name = "boba", label = "Boba", image = "boba.webp", cost = 2 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Strawberry Boba", category = "Drinks", station = "Drinks", cookTime = 10, price = 15,
                outputItem = "bubbletea_strawberry", image = "bubbletea_strawberry.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 10, thirst = 40, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "boba", name = "boba", label = "Boba", image = "boba.webp", cost = 2 }, amount = 1 },
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "strawberry", name = "strawberry", label = "Strawberry", image = "strawberry.webp", cost = 3 }, amount = 1 }
                }
            },
            {
                label = "Filter Coffee", category = "Drinks", station = "Drinks", cookTime = 5, price = 6,
                outputItem = "coffee", image = "coffee.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 25, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "rawcoffee", name = "rawcoffee", label = "Raw Coffee", image = "rawcoffee.webp", cost = 1 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Bottled Water", category = "Drinks", station = "Drinks", cookTime = 2, price = 4,
                outputItem = "water_bottle", image = "water_bottle.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 0, thirst = 40, stamina = 0, armor = 0 },
                ingredients = {
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            }
        }
    },

    -- ==========================================
    -- 🍹 7. JUICE & ICE CREAM STAND (19 Çeşit)
    -- ==========================================
    juice_stand = {
        label = "Juice & Ice Cream",
        description = "template_juice_stand_desc",
        icon = "ph ph-ice-cream",
        recipes = {
            -- Meyve Suları
            {
                label = "Fresh Orange Juice", category = "Drinks", station = "Drinks", cookTime = 8, price = 12,
                outputItem = "orange_juice", image = "orange_juice.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 5, thirst = 45, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "orange", name = "orange", label = "Orange", image = "orange.webp", cost = 2 }, amount = 2 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Watermelon Cooler", category = "Drinks", station = "Drinks", cookTime = 8, price = 14,
                outputItem = "watermelon_juice", image = "watermelon_juice.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 10, thirst = 50, stamina = 20, armor = 0 },
                ingredients = {
                    { item = { id = "watermelon", name = "watermelon", label = "Watermelon", image = "watermelon.webp", cost = 3 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Fresh Tomato Juice", category = "Drinks", station = "Drinks", cookTime = 8, price = 10,
                outputItem = "tomato_juice", image = "tomato_juice.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 5, thirst = 35, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "tomato", name = "tomato", label = "Tomato", image = "tomato.webp", cost = 2 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Pineapple Splash", category = "Drinks", station = "Drinks", cookTime = 8, price = 12,
                outputItem = "pineapple_juice", image = "pineapple_juice.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 10, thirst = 40, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "pineapple", name = "pineapple", label = "Pineapple", image = "pineapple.webp", cost = 3 }, amount = 1 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Fresh Lemonade", category = "Drinks", station = "Drinks", cookTime = 8, price = 10,
                outputItem = "lemonade_juice", image = "lemonade_juice.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 5, thirst = 45, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "lemon", name = "lemon", label = "Lemon", image = "lemon.webp", cost = 1 }, amount = 2 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Cranberry Juice", category = "Drinks", station = "Drinks", cookTime = 8, price = 12,
                outputItem = "cranberry_juice", image = "cranberry_juice.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 5, thirst = 40, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "cranberry", name = "cranberry", label = "Cranberry", image = "cranberry.webp", cost = 2 }, amount = 2 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Healthy Carrot Juice", category = "Drinks", station = "Drinks", cookTime = 8, price = 10,
                outputItem = "carrot_juice", image = "carrot_juice.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 35, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "carrot", name = "carrot", label = "Carrot", image = "carrot.webp", cost = 1 }, amount = 2 },
                    { item = { id = "water", name = "water", label = "Water", image = "water.webp", cost = 1 }, amount = 1 }
                }
            },
            -- Dondurmalar
            {
                label = "Vanilla Ice Cream", category = "Desserts", station = "Prep", cookTime = 10, price = 14,
                outputItem = "vanilla_icecream", image = "vanilla_icecream.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 10, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "vanilla", name = "vanilla", label = "Vanilla", image = "vanilla.webp", cost = 2 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Chocolate Ice Cream", category = "Desserts", station = "Prep", cookTime = 10, price = 14,
                outputItem = "chocolate_icecream", image = "chocolate_icecream.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 10, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "chocolate", name = "chocolate", label = "Chocolate", image = "chocolate.webp", cost = 2 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Strawberry Ice Cream", category = "Desserts", station = "Prep", cookTime = 10, price = 15,
                outputItem = "strawberry_icecream", image = "strawberry_icecream.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 10, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "strawberry", name = "strawberry", label = "Strawberry", image = "strawberry.webp", cost = 3 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Mint Ice Cream", category = "Desserts", station = "Prep", cookTime = 10, price = 12,
                outputItem = "mint_icecream", image = "mint_icecream.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 10, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "mint", name = "mint", label = "Mint", image = "mint.webp", cost = 1 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Berry Ice Cream", category = "Desserts", station = "Prep", cookTime = 10, price = 14,
                outputItem = "berry_icecream", image = "berry_icecream.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 10, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "blueberry", name = "blueberry", label = "Blueberry", image = "blueberry.webp", cost = 2 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Caramel Ice Cream", category = "Desserts", station = "Prep", cookTime = 10, price = 14,
                outputItem = "caramel_icecream", image = "caramel_icecream.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 10, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 1 },
                    { item = { id = "caramel", name = "caramel", label = "Caramel", image = "caramel.webp", cost = 2 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Bubblegum Ice Cream", category = "Desserts", station = "Prep", cookTime = 10, price = 15,
                outputItem = "bubblegum_icecream", image = "bubblegum_icecream.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 10, stamina = 10, armor = 0 },
                ingredients = {
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "sugar", name = "sugar", label = "Sugar", image = "sugar.webp", cost = 1 }, amount = 2 },
                    { item = { id = "cherry", name = "cherry", label = "Cherry", image = "cherry.webp", cost = 2 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Choco-Strawberry Ice Cream", category = "Desserts", station = "Prep", cookTime = 12, price = 18,
                outputItem = "chocolate_strawberry_icecream", image = "chocolate_strawberry_icecream.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 20, thirst = 10, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "chocolate", name = "chocolate", label = "Chocolate", image = "chocolate.webp", cost = 2 }, amount = 1 },
                    { item = { id = "strawberry", name = "strawberry", label = "Strawberry", image = "strawberry.webp", cost = 3 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Strawberry-Mint Ice Cream", category = "Desserts", station = "Prep", cookTime = 12, price = 18,
                outputItem = "strawberry_mint_icecream", image = "strawberry_mint_icecream.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 20, thirst = 10, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "strawberry", name = "strawberry", label = "Strawberry", image = "strawberry.webp", cost = 3 }, amount = 1 },
                    { item = { id = "mint", name = "mint", label = "Mint", image = "mint.webp", cost = 1 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Strawberry-Vanilla Ice Cream", category = "Desserts", station = "Prep", cookTime = 12, price = 18,
                outputItem = "strawberry_vanilla_icecream", image = "strawberry_vanilla_icecream.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 20, thirst = 10, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "strawberry", name = "strawberry", label = "Strawberry", image = "strawberry.webp", cost = 3 }, amount = 1 },
                    { item = { id = "vanilla", name = "vanilla", label = "Vanilla", image = "vanilla.webp", cost = 2 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Vanilla-Berry Ice Cream", category = "Desserts", station = "Prep", cookTime = 12, price = 16,
                outputItem = "vanilla_berry_icecream", image = "vanilla_berry_icecream.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 20, thirst = 10, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "vanilla", name = "vanilla", label = "Vanilla", image = "vanilla.webp", cost = 2 }, amount = 1 },
                    { item = { id = "blueberry", name = "blueberry", label = "Blueberry", image = "blueberry.webp", cost = 2 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            },
            {
                label = "Vanilla-Mint Ice Cream", category = "Desserts", station = "Prep", cookTime = 12, price = 14,
                outputItem = "vanilla_mint_icecream", image = "vanilla_mint_icecream.webp", inStock = true, whitelisted = false,
                buffs = { hunger = 15, thirst = 10, stamina = 15, armor = 0 },
                ingredients = {
                    { item = { id = "milk", name = "milk", label = "Milk", image = "milk.webp", cost = 2 }, amount = 1 },
                    { item = { id = "vanilla", name = "vanilla", label = "Vanilla", image = "vanilla.webp", cost = 2 }, amount = 1 },
                    { item = { id = "mint", name = "mint", label = "Mint", image = "mint.webp", cost = 1 }, amount = 1 },
                    { item = { id = "ice", name = "ice", label = "Ice", image = "ice.webp", cost = 1 }, amount = 1 }
                }
            }
        }
    }
}