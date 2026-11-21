-- aty_weed/data.sql (aty pack, added 2026-11-21). Collation set to utf8mb4_unicode_ci to match players.
CREATE TABLE IF NOT EXISTS `aty_weed` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `weedId` int(11) DEFAULT NULL,
  `owner` varchar(55) DEFAULT NULL,
  `dna` varchar(50) DEFAULT NULL,
  `dnaMultiplier` int(11) DEFAULT NULL,
  `coords` longtext DEFAULT NULL,
  `indoor` bit(1) DEFAULT NULL,
  `fingerprints` longtext DEFAULT NULL,
  `born` int(11) DEFAULT NULL,
  `tick` int(11) DEFAULT NULL,
  `water` int(11) DEFAULT NULL,
  `fertilizer` int(11) DEFAULT NULL,
  `growth` int(11) DEFAULT NULL,
  `quality` int(11) DEFAULT NULL,
  `health` int(11) DEFAULT NULL,
  `stage` int(11) DEFAULT NULL,
  `bucket` int(11) DEFAULT 0,
  `speedMultiplier` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=104 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_weed_buildings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(50) DEFAULT NULL,
  `owner` varchar(55) DEFAULT NULL,
  `bucket` int(11) DEFAULT NULL,
  `pin` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_weed_racks` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner` varchar(55) DEFAULT NULL,
  `coords` longtext DEFAULT NULL,
  `weed_type` varchar(50) DEFAULT NULL,
  `amount` int(11) DEFAULT 0,
  `time_placed` int(11) DEFAULT 0,
  `bucket` int(11) DEFAULT 0,
  `fingerprints` longtext DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_weed_equipment` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `type` varchar(50) DEFAULT NULL, -- 'uv_lamp' or 'heater'
  `owner` varchar(55) DEFAULT NULL,
  `coords` longtext DEFAULT NULL,
  `bucket` int(11) DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;