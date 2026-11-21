-- aty_fishing/data.sql (aty pack, added 2026-11-21). Collation set to utf8mb4_unicode_ci to match players.
CREATE TABLE IF NOT EXISTS `aty_fishing` (
	`id` int(11) NOT NULL AUTO_INCREMENT,
	`identifier` varchar(255) NOT NULL,
	`name` varchar(255) NOT NULL,
	`experience` int(11) NOT NULL,
	`playerLevel` int(11) NOT NULL,
	`tasks` longtext NOT NULL,
	`dailyStats` longtext DEFAULT NULL,
	 PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;