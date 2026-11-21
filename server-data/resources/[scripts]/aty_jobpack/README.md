# 🛠️ aty_jobpack - Advanced Job Pack

A modern, optimized, and versatile job pack for FiveM. It offers your players a unique experience with a level system, achievements, and group-based cooperative play.

---

## 🌟 Key Features

- **📈 Level & XP System:** Unlock new missions and vehicles as you progress and gain experience in each job.
- **🏆 Achievement System:** Earn rewards when you reach specific milestones throughout your career.
- **👥 Lobby & Group System:** Create lobbies with your friends and complete missions together, sharing the rewards.
- **🚛 Advanced Truck Dealership:** Buy better trucks with your hard-earned money to carry heavier loads.
- **🌍 Multi-Language Support:** English, Turkish, German, French, and Spanish languages are included.
- **🔧 Flexible Structure:** Integrated with `ox_lib`, supports both Target (Target-based) and classic marker systems.
- **📊 Database Persistence:** All progress, purchased vehicles, and statistics are stored in the SQL database.

---

## 💼 Included Jobs

| Job                | Description                               | Features                                  |
| :----------------- | :---------------------------------------- | :---------------------------------------- |
| **🚛 Trucker**     | Transport cargo between cities.           | 20+ Missions, Trailer System, Truck Shop  |
| **🗑️ Garbage**     | Keep the city clean by collecting trash.  | 2-4 Player Groups, Regional Zones         |
| **📦 Delivery**    | Deliver packages with a Boxville van.     | Express Deliveries, Level-based Routes    |
| **⚡ Electrician** | Repair street lamps and transformers.     | Custom Mini-game, City-wide Repair Routes |
| **🚜 Farming**     | Cultivate the land and tend to livestock. | Plowing, Milking Cows, Catching Chickens  |

---

## 🚀 Installation Guide

1.  **Database Setup:**
    - Import the `aty_jobpack.sql` file into your database.
2.  **File Placement:**
    - Copy the `aty_jobpack` folder into your `resources` directory.
3.  **Dependencies:**
    - Ensure the following resources are installed and started **before** this one:
      - `aty_lib` (framework / inventory bridge — **required**)
      - `ox_lib`
      - A supported framework: `es_extended` (ESX) or `qb-core` (QBCore)
      - `ox_target` or `qb-target` (only when `Config.Target = true`)
4.  **Configuration:**
    - Open `shared/config.lua` and customize it for your server.
    - Set `Config.Locale = 'en'` for English (or your preferred language).
5.  **Activation:**
    - Add `ensure aty_jobpack` to your `server.cfg` file.

---

## ⚙️ Configuration (Config) Details

Key settings you can modify in `shared/config.lua`:

- **Target Usage:** `Config.Target = true/false` - Toggles the target system on or off.
- **Developer Mode:** `Config.DevTool = true/false` - Used for coordinate fixing and mapping.
- **Job Coordinates:** Start points, NPC models, and vehicle spawn points are fully customizable for each job.
- **Vehicle Lists:** Prices and capacities for vehicles in the Truck Dealership can be adjusted.

---

## 📖 User Manual

### 1. Starting a Job

Go to the job icons (Blips) on the map and speak with the relevant NPC. Open the **"Mission List"** to select a mission appropriate for your level.

### 2. Group Play

Before starting a mission, you can create a lobby or join a friend's lobby. When the mission is completed, rewards are shared among lobby members.

### 3. Progression

Each completed mission earns you **XP (Experience Points)**. Once you reach the thresholds defined in `shared/levels.lua`, you will level up. Higher levels unlock more profitable routes.

### 4. Buying Trucks

Owning your own truck in the Trucker job increases your capacity and income. You can purchase new vehicles from the Truck Dealership at the job headquarters.

---

## 🛠️ Technical Support & Contact

If you encounter any issues or have suggestions, please get in touch via Discord.

**Developer:** `atiysu`
**Version:** `1.1.7`

> **Note:** For optimal performance, it is recommended to keep your FiveM server artifacts up to date (LUA 5.4 support).
