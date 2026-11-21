-- aty_jobpack/aty_jobpack.sql (aty pack, added 2026-11-21). Collation set to utf8mb4_unicode_ci to match players.
-- Main Table for aty_jobpack progression
CREATE TABLE IF NOT EXISTS `aty_jobpack` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(50) NOT NULL,
    `name` VARCHAR(100) NOT NULL,
    `experience` INT(11) DEFAULT 0,
    `totalEarnings` INT(11) DEFAULT 0,
    `currentStreak` INT(11) DEFAULT 0,
    `owned_trucks` LONGTEXT DEFAULT NULL,
    `missionHistory` LONGTEXT DEFAULT NULL,
    `achievements` LONGTEXT DEFAULT NULL,
    `jobStats` LONGTEXT DEFAULT NULL,
    `dailyEarnings` LONGTEXT DEFAULT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Farming Items (Optional: Required if using SQL-based inventory like ESX Legacy/Extended)
-- INSERT IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`) VALUES
-- ('bucket', 'Empty Bucket', 1, 0, 1),
-- ('milk_bucket', 'Milk Bucket', 2, 0, 1),
-- ('packaged_chicken', 'Packaged Chicken', 1, 0, 1);

