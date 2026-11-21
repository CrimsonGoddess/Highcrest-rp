Tasks = {
    -- Tier 1: Basics
    {
        id = "task-1",
        label = "Beginner Fisherman",
        description = "Catch 5 fishes of any kind to earn your first stripes.",
        goal = 5,
        exp = 100,
        reward = 500,
        requiredFish = nil
    },
    {
        id = "task-2",
        label = "Seaweed Collector",
        description = "Clean up the ocean by catching 5 pieces of seaweed.",
        goal = 5,
        exp = 50,
        reward = 200,
        requiredFish = "seaweed"
    },

    -- Tier 2: Specific Species
    {
        id = "task-3",
        label = "Salmon Specialist",
        description = "Catch 15 Salmons to master the river currents.",
        goal = 15,
        exp = 250,
        reward = 1500,
        requiredFish = "fish_salmon"
    },
    {
        id = "task-4",
        label = "Bass Enthusiast",
        description = "Catch 20 Bass fish. They're common but require consistency.",
        goal = 20,
        exp = 200,
        reward = 1000,
        requiredFish = "fish_bass"
    },
    {
        id = "task-5",
        label = "Cod Commander",
        description = "Catch 10 Cod fish to show your maritime skills.",
        goal = 10,
        exp = 300,
        reward = 2000,
        requiredFish = "fish_cod"
    },

    -- Tier 3: Professional Catching
    {
        id = "task-6",
        label = "Tuna Titan",
        description = "Catch 10 Tunas. These powerful fish will test your strength.",
        goal = 10,
        exp = 600,
        reward = 5000,
        requiredFish = "fish_tuna"
    },
    {
        id = "task-7",
        label = "Marlin Master",
        description = "Catch 5 Blue Marlins. One of the fastest fish in the sea.",
        goal = 5,
        exp = 1000,
        reward = 12000,
        requiredFish = "fish_marlin"
    },

    -- Tier 4: Legendary & Special
    {
        id = "task-8",
        label = "The Great White Legend",
        description = "Defeat the sea's apex predator. Catch 3 Great White Sharks.",
        goal = 3,
        exp = 5000,
        reward = 50000,
        requiredFish = "fish_shark"
    },
    {
        id = "task-9",
        label = "Golden Goldfish",
        description = "Catch a Goldfish. It's rare and brings good fortune.",
        goal = 1,
        exp = 2000,
        reward = 10000,
        requiredFish = "fish_goldfish"
    },
    {
        id = "task-10",
        label = "Ocean's Bounty",
        description = "Find 5 Treasure Chests hidden in the deep blue.",
        goal = 5,
        exp = 2500,
        reward = 75000,
        requiredFish = "treasure_chest"
    },

    -- Diving Tasks
    {
        id = "task-11",
        label = "Antique Collector",
        description = "Collect 25 Antique Coins while diving in shipwrecks.",
        goal = 25,
        exp = 1000,
        reward = 15000,
        requiredFish = "antique_coin"
    },
    {
        id = "task-12",
        label = "Sunken Gold",
        description = "Recover 5 Gold Bars from the ocean floor.",
        goal = 5,
        exp = 5000,
        reward = 100000,
        requiredFish = "gold_bar"
    },
    {
        id = "task-13",
        label = "Pearl Seeker",
        description = "Gather 15 Ocean Pearls from the dangerous reefs.",
        goal = 15,
        exp = 2000,
        reward = 35000,
        requiredFish = "pearl"
    }
}