# aty_weed - Professional Weed Growing & Genetic Simulation

`aty_weed` is an advanced, highly optimized, and feature-complete weed growing system designed for FiveM servers (supports both ESX and QB-Core). It goes beyond simple "click-to-plant" mechanics by introducing realistic genetic breeding, precise equipment placement, and forensic evidence.

---

## 🌟 CORE FEATURES

### 🪴 Advanced Growth Simulation

- **Dynamic Growth**: 5 visual stages of growth with distinct models for indoor and outdoor environments.
- **Optimization**: Prop-based rendering where plants only exist on the client-side when the player is in range (`DrawDistance`).
- **Plant Care**: Plants require constant maintenance of **Water** and **Fertilizer** levels. Neglect leads to health loss and lower quality, while over-care (spamming) can damage or kill the plant.
- **Indoor vs. Outdoor**: Outdoor plants grow at normal speeds. Indoor plants require **UV Lamps** and **Electric Heaters** to thrive; otherwise, they suffer a 90% growth penalty.

### 🧬 Genetic System & Breeding

- **Strain-Specific DNA**: Seeds come in different strains (Sativa, Indica, Skunk, Haze), each with its own growth speed and quality multipliers.
- **Cross-Pollination**: Growing different strains within 3 meters of each other (once they reach Stage 3) allows for natural cross-pollination.
- **Hybrid Seeds**: A pollinated plant will yield a **Hybrid Seed** upon harvest. These seeds are genetically superior, combining traits from both parent plants.

### 💡 Equipment & Precision Placement

- **Interactive Equipment**: Purchase and place **UV Lamps**, **Electric Heaters**, and **Drying Racks**.
- **Precision UI**: Use a high-quality placement system with dedicated controls:
  - **Arrow Keys**: Move the object horizontally.
  - **Shift / Ctrl**: Move the object up and down.
  - **Mouse Wheel**: Rotate the object.
- **Placement Validation**:
  - **UV Lamps** must be hung under a ceiling (system check).
  - **Heaters** must be placed near a wall (max 0.3m).
- **Stealing & Destruction**: Players can interact with equipment owned by others to **Steal** (pickup) or **Destroy** it, featuring custom progress bars and animations.

### 🧺 Curing (Drying) & Forensics

- **Drying Racks**: Harvested "Wet Weed" cannot be sold immediately. It must be hung on racks to cure into sellable "Dry Weed".
- **Forensics (Fingerprints)**: Every player who interacts with a plant or a rack (watering, harvesting, hanging weed) leaves fingerprints.
- **Police Investigation**: Police officers can inspect equipment and plants to find fingerprints of players involved in the operation.

### 🏠 Property System (Weed Farms)

- **Purchasable Buildings**: Integrated system for buying specific buildings as weed farms.
- **Instancing (Routing Buckets)**: Each owned farm exists in its own routing bucket, allowing multiple players/groups to own the same interior without seeing each other.
- **Lock Management**: Owners can knock on doors to be let in or manage access.

### 💰 Economy & Processing

- **Corner Selling**: A dedicated command `/cornersell` to start selling joints or bags to local NPCs. Features a unique UI, price negotiation, and police dispatch risks.
- **Drug Runs**: A mission-based delivery system where players use a vehicle to transport large quantities of product.
- **Processing**:
  - **Rolling**: Turn dry weed into low, medium, or high-quality joints using the roll menu.
  - **Bagging**: Pack dried weed into small, medium, or large bags.
  - **Bricks**: Combine multiple bags into a "Weed Brick" for large-scale distribution.

---

## 🛠 INSTALLATION

### 1. Database

Import the `data.sql` file into your MySQL database to create the necessary tables for plants, equipment, and buildings.

### 2. Item Configuration

Add the items to your inventory system (`ox_inventory/data/items.lua` or `qb-core/shared/items.lua`).

**Example for ox_inventory:**

```lua
['weed_seed'] = { label = 'Weed Seed', weight = 10, stack = true, close = true },
['weed_seed_sativa'] = { label = 'Sativa Seed', weight = 10, stack = true, close = true },
['weed_seed_indica'] = { label = 'Indica Seed', weight = 10, stack = true, close = true },
['weed_seed_skunk'] = { label = 'Skunk Seed', weight = 10, stack = true, close = true },
['weed_seed_haze'] = { label = 'Haze Seed', weight = 10, stack = true, close = true },
['weed_seed_hybrid'] = { label = 'Hybrid Seed', weight = 10, stack = true, close = true },
['uv_lamp'] = { label = 'UV Lamp', weight = 500, stack = true, close = true },
['heater'] = { label = 'Electric Heater', weight = 500, stack = true, close = true },
['drying_rack'] = { label = 'Drying Rack', weight = 1000, stack = true, close = true },
['wet_weed_low'] = { label = 'Wet Low Quality Weed', weight = 20, stack = true, close = true },
-- Add other qualities (medium, high, premium) and finished joints/bags...
```

### 3. Images

Copy the icons from the `needs/image` folder to your inventory's UI images directory.

---

## 📖 USAGE GUIDE

### Step 1: Planting

Pick up seeds from the **Weed Shop**. Find a suitable location (nature or inside an owned farm). Use the seed to start the planting animation.

### Step 2: Maintenance

Check your plants regularly. Use **Water Bottles/Cans** and **Fertilizers** (Normal, Advanced, Super) to keep stats high. High stats result in high-quality yields.

### Step 3: Equipment Setup (Indoor Only)

If you are growing inside a building, place a **UV Lamp** and a **Heater** nearby. Use the precision placement mode to ensure the lamp is under a ceiling and the heater is against a wall.

### Step 4: Harvesting & Curing

When the plant reaches "Harvestable" status, harvest it to receive **Wet Weed**. Place a **Drying Rack** and add the wet weed. After the curing time (configurable), collect your dried product.

### Step 5: Processing & Selling

Use **Rolling Paper** to make joints or **Empty Bags** to pack weed. Once ready, use `/cornersell` near NPCs to start making money, or coordinate with others for a large-scale **Drug Run**.

---

## ⚙️ CONFIGURATION (`shared/config.lua`)

- `TickRate`: Time between growth updates.
- `InteriorGrowthPenalty`: Multiplier applied if equipment is missing indoors.
- `Breeding`: Radius and chance for cross-pollination.
- `ActionCooldown`: Prevents spamming interactions.
- `DnaChances`: DNA distribution for standard seeds.
- `PlantZones`: PolyZone definitions for where planting is allowed.
- `EnterableBuildings`: List of purchasable farm locations.

---

## ⌨️ COMMANDS

- `/cornersell`: Toggle corner selling mode.
- `/giveweeditems`: Admin command to give all base items.
- `/giveweedseeds`: Admin command to give all genetic seed types.

---

**Version**: 2.0.0
**Author**: atiysu
