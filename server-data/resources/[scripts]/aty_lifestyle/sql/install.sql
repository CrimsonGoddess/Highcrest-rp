-- aty_lifestyle: the resource creates these tables on start; this file is for manual installs.

CREATE TABLE IF NOT EXISTS `aty_lifestyle_meta` (
    `k` VARCHAR(128) NOT NULL PRIMARY KEY,
    `v` VARCHAR(255) NOT NULL
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_lifestyle_profiles` (
    `identifier` VARCHAR(64) NOT NULL PRIMARY KEY,
    `name` VARCHAR(64) NOT NULL DEFAULT '',
    `stats` TEXT NOT NULL,
    `skills` TEXT NOT NULL,
    `energy` FLOAT NOT NULL DEFAULT 100,
    `energy_at` INT UNSIGNED NOT NULL DEFAULT 0,
    `daily` TEXT NOT NULL,
    `cond` TEXT NOT NULL,
    `title` VARCHAR(32) NULL,
    `achievements` TEXT NOT NULL,
    `counters` TEXT NOT NULL,
    `certs` TEXT NOT NULL,
    `settings` TEXT NOT NULL,
    `flags` TEXT NOT NULL,
    `pending` TEXT NOT NULL,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_lifestyle_records` (
    `metric` VARCHAR(40) NOT NULL,
    `period` VARCHAR(10) NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `name` VARCHAR(64) NOT NULL DEFAULT '',
    `value` DOUBLE NOT NULL DEFAULT 0,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`metric`, `period`, `identifier`),
    KEY `ix_board` (`metric`, `period`, `value`)
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_lifestyle_stations` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `type` VARCHAR(24) NOT NULL,
    `venue` VARCHAR(32) NOT NULL DEFAULT '',
    `x` DOUBLE NOT NULL, `y` DOUBLE NOT NULL, `z` DOUBLE NOT NULL, `h` DOUBLE NOT NULL DEFAULT 0,
    `data` TEXT NOT NULL,
    `enabled` TINYINT(1) NOT NULL DEFAULT 1,
    `created_by` VARCHAR(64) NOT NULL DEFAULT '',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_lifestyle_routes` (
    `id` VARCHAR(32) NOT NULL PRIMARY KEY,
    `label` VARCHAR(48) NOT NULL,
    `kind` VARCHAR(8) NOT NULL,
    `checkpoints` TEXT NOT NULL,
    `created_by` VARCHAR(64) NOT NULL DEFAULT '',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_lifestyle_ledger` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `request_id` VARCHAR(40) NOT NULL,
    `kind` VARCHAR(16) NOT NULL,
    `actor` VARCHAR(64) NOT NULL DEFAULT '',
    `target` VARCHAR(64) NOT NULL DEFAULT '',
    `amount` INT NOT NULL DEFAULT 0,
    `activity` VARCHAR(24) NOT NULL DEFAULT '',
    `ref` VARCHAR(40) NOT NULL DEFAULT '',
    `meta` TEXT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY `ix_kind` (`kind`, `created_at`),
    KEY `ix_actor` (`actor`)
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_lifestyle_art` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `artist` VARCHAR(64) NOT NULL,
    `artist_name` VARCHAR(64) NOT NULL DEFAULT '',
    `artist_skill` FLOAT NOT NULL DEFAULT 0,
    `title` VARCHAR(64) NOT NULL,
    `image` MEDIUMTEXT NOT NULL,
    `thumb` TEXT NOT NULL,
    `status` VARCHAR(12) NOT NULL DEFAULT 'owned',
    `reports` INT UNSIGNED NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `sold_at` TIMESTAMP NULL DEFAULT NULL,
    KEY `ix_status` (`status`, `sold_at`),
    KEY `ix_artist` (`artist`)
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_lifestyle_memberships` (
    `identifier` VARCHAR(64) NOT NULL,
    `venue` VARCHAR(32) NOT NULL,
    `expires_at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`identifier`, `venue`)
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_lifestyle_venues` (
    `venue` VARCHAR(32) NOT NULL PRIMARY KEY,
    `data` TEXT NOT NULL
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_lifestyle_tournaments` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(48) NOT NULL,
    `game` VARCHAR(16) NOT NULL,
    `mode` VARCHAR(16) NOT NULL,
    `venue` VARCHAR(32) NOT NULL,
    `size` TINYINT UNSIGNED NOT NULL,
    `fee` INT UNSIGNED NOT NULL DEFAULT 0,
    `sponsor` INT UNSIGNED NOT NULL DEFAULT 0,
    `status` VARCHAR(12) NOT NULL,
    `entries` TEXT NOT NULL,
    `bracket` TEXT NOT NULL,
    `created_by` VARCHAR(64) NOT NULL,
    `creator_name` VARCHAR(64) NOT NULL DEFAULT '',
    `winner` VARCHAR(64) NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `finished_at` TIMESTAMP NULL DEFAULT NULL,
    KEY `ix_status` (`status`)
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
