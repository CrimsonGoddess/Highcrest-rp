-- aty_restaurant/data/install.sql (aty pack, added 2026-11-21). Collation set to utf8mb4_unicode_ci to match players.
CREATE TABLE IF NOT EXISTS `aty_restaurants` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner_citizenid` varchar(50) NOT NULL,
  `name` varchar(50) NOT NULL,
  `state` tinyint(4) NOT NULL DEFAULT 0, -- 0: Closed, 1: Player, 2: NPC, 3: Sealed
  `cash` int(11) NOT NULL DEFAULT 0,
  `hygiene` float NOT NULL DEFAULT 100.0,
  `reputation` float NOT NULL DEFAULT 50.0,
  `data` longtext NOT NULL DEFAULT '{}', -- JSON: Roles, Employees, Menus
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_restaurant_stations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `restaurant_id` int(11) NOT NULL,
  `type` varchar(50) NOT NULL, -- grill, fryer, prep_board
  `coords` longtext NOT NULL, -- JSON coordinates
  `pollution` float NOT NULL DEFAULT 0.0,
  PRIMARY KEY (`id`),
  KEY `restaurant_id` (`restaurant_id`),
  CONSTRAINT `fk_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `aty_restaurants` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_player_biometrics` (
  `citizenid` varchar(50) NOT NULL,
  `allergy` varchar(50) DEFAULT NULL,
  `total_carbs` float NOT NULL DEFAULT 0.0,
  `total_protein` float NOT NULL DEFAULT 0.0,
  `total_fat` float NOT NULL DEFAULT 0.0,
  PRIMARY KEY (`citizenid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_restaurant_tenders` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `restaurant_id` int(11) NOT NULL,
  `item_name` varchar(50) NOT NULL,
  `amount_needed` int(11) NOT NULL DEFAULT 0,
  `price_per_unit` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `restaurant_id` (`restaurant_id`),
  CONSTRAINT `fk_tender_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `aty_restaurants` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;




CREATE TABLE IF NOT EXISTS `aty_restaurant_freezers` (
  `restaurant_id` int(11) NOT NULL,
  `station_id` int(11) NOT NULL,
  `items` longtext NOT NULL DEFAULT '{}',
  PRIMARY KEY (`restaurant_id`, `station_id`),
  CONSTRAINT `fk_freezer_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `aty_restaurants` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_restaurant_sales` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `restaurant_id` int(11) NOT NULL,
  `item_name` varchar(100) NOT NULL,
  `price` int(11) NOT NULL DEFAULT 0,
  `quantity` int(11) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `restaurant_id` (`restaurant_id`),
  CONSTRAINT `fk_sales_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `aty_restaurants` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_restaurant_pending_deliveries` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `restaurant_id` int(11) NOT NULL,
  `citizenid` varchar(50) NOT NULL,
  `items` longtext NOT NULL, -- JSON
  `total_cost` int(11) NOT NULL DEFAULT 0,
  `status` varchar(20) NOT NULL DEFAULT 'in_transit', -- in_transit, pending
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `restaurant_id` (`restaurant_id`),
  CONSTRAINT `fk_pending_delivery_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `aty_restaurants` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_pizza_boxes` (
  `id` varchar(100) NOT NULL,
  `coords` longtext NOT NULL,
  `heading` float NOT NULL DEFAULT 0.0,
  `pizzaType` varchar(50) NOT NULL,
  `slices` int(11) NOT NULL DEFAULT 6,
  `isOpen` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_restaurant_prep_stock` (
  `restaurant_id` int(11) NOT NULL,
  `station_id` int(11) NOT NULL,
  `items` longtext NOT NULL DEFAULT '[]',
  PRIMARY KEY (`restaurant_id`, `station_id`),
  CONSTRAINT `fk_prep_stock_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `aty_restaurants` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_restaurant_runtime_state` (
  `state_key` varchar(64) NOT NULL,
  `payload` longtext NOT NULL,
  PRIMARY KEY (`state_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
