-- velthir_tatto/sql/install.sql (aty pack, added 2026-11-21). Collation set to utf8mb4_unicode_ci to match players.
-- velthir_tatto tables (the resource also creates them on first start)

CREATE TABLE IF NOT EXISTS `velthir_tatto_players` (
    `owner` VARCHAR(80) NOT NULL,
    `catalog` LONGTEXT NULL,
    `ink` LONGTEXT NULL,
    `updated_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `velthir_tatto_atlas` (
    `id` VARCHAR(32) NOT NULL,
    `owner` VARCHAR(80) NOT NULL,
    `zone` VARCHAR(16) NOT NULL,
    `data` LONGTEXT NOT NULL,
    `artist` VARCHAR(80) NULL,
    `created_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `velthir_tatto_designs` (
    `id` VARCHAR(32) NOT NULL,
    `owner` VARCHAR(80) NOT NULL,
    `name` VARCHAR(64) NOT NULL,
    `data` LONGTEXT NOT NULL,
    `thumb` MEDIUMTEXT NULL,
    `created_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `velthir_tatto_addons` (
    `id` VARCHAR(32) NOT NULL,
    `owner` VARCHAR(80) NOT NULL,
    `zone` VARCHAR(16) NOT NULL,
    `face` VARCHAR(16) NULL,
    `name` VARCHAR(64) NOT NULL,
    `data` LONGTEXT NOT NULL,
    `thumb` MEDIUMTEXT NULL,
    `artist_name` VARCHAR(64) NULL,
    `created_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `owner` (`owner`),
    KEY `created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `velthir_tatto_logs` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `artist` VARCHAR(80) NULL,
    `customer` VARCHAR(80) NOT NULL,
    `studio` VARCHAR(32) NULL,
    `total` INT NOT NULL DEFAULT 0,
    `items` TEXT NULL,
    `detail` MEDIUMTEXT NULL,
    `created_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `artist` (`artist`, `created_at`),
    KEY `studio` (`studio`, `created_at`),
    KEY `created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `velthir_tatto_sources` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `atlas_id` VARCHAR(32) NOT NULL,
    `owner` VARCHAR(80) NOT NULL,
    `zone` VARCHAR(16) NOT NULL,
    `url` VARCHAR(600) NULL,
    `mime` VARCHAR(32) NULL,
    `data` LONGTEXT NULL,
    `artist` VARCHAR(80) NULL,
    `created_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `atlas_id` (`atlas_id`),
    KEY `owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `velthir_tatto_studios` (
    `id` VARCHAR(32) NOT NULL,
    `margin` INT NOT NULL DEFAULT 0,
    `updated_by` VARCHAR(80) NULL,
    `updated_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `velthir_tatto_owners` (
    `studio` VARCHAR(32) NOT NULL,
    `owner` VARCHAR(80) NOT NULL,
    `owner_name` VARCHAR(64) NULL,
    `balance` BIGINT NOT NULL DEFAULT 0,
    `price` INT NOT NULL DEFAULT 0,
    `bought_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`studio`),
    KEY `owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `velthir_tatto_staff` (
    `studio` VARCHAR(32) NOT NULL,
    `key` VARCHAR(80) NOT NULL,
    `name` VARCHAR(64) NULL,
    `commission` INT NOT NULL DEFAULT 0,
    `hired_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`studio`, `key`),
    KEY `key` (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ---------------------------------------------------------------
-- ESX job (QB / QBX: see README)
-- ---------------------------------------------------------------
-- INSERT INTO `jobs` (`name`, `label`) VALUES ('tattoo', 'Tattoo Studio');
-- INSERT INTO `job_grades` (`job_name`, `grade`, `name`, `label`, `salary`, `skin_male`, `skin_female`) VALUES
--   ('tattoo', 0, 'apprentice', 'Apprentice', 150, '{}', '{}'),
--   ('tattoo', 1, 'artist', 'Artist', 250, '{}', '{}'),
--   ('tattoo', 2, 'senior', 'Senior Artist', 350, '{}', '{}'),
--   ('tattoo', 3, 'boss', 'Studio Owner', 500, '{}', '{}');
-- INSERT INTO `addon_account` (`name`, `label`, `shared`) VALUES ('society_tattoo', 'Tattoo Studio', 1);
-- INSERT INTO `addon_account_data` (`account_name`, `money`, `owner`) VALUES ('society_tattoo', 0, NULL);
