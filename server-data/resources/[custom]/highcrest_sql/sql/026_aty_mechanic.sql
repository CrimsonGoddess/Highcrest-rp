-- aty_mechanic/sql/install.sql (aty pack, added 2026-11-21). Collation set to utf8mb4_unicode_ci to match players.
-- aty_mechanic install. The resource creates these on its own at start; this file is for manual setups.

CREATE TABLE IF NOT EXISTS `aty_mechanic_meta` (
  `k` VARCHAR(32) NOT NULL PRIMARY KEY,
  `v` VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_mechanic_builds` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `plate` VARCHAR(12) NOT NULL,
  `owner` VARCHAR(64) NOT NULL,
  `model` BIGINT NOT NULL,
  `build` LONGTEXT NOT NULL,
  `owned` LONGTEXT NOT NULL,
  `schema_v` TINYINT UNSIGNED NOT NULL DEFAULT 1,
  `version` INT UNSIGNED NOT NULL DEFAULT 0,
  `mileage_m` BIGINT UNSIGNED NOT NULL DEFAULT 0,
  `reconciled_at` TIMESTAMP NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_plate_owner` (`plate`, `owner`),
  KEY `ix_plate` (`plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_mechanic_quotes` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `ref` VARCHAR(16) NOT NULL,
  `session_id` VARCHAR(40) NOT NULL,
  `shop_id` VARCHAR(32) NOT NULL,
  `mechanic` VARCHAR(64) NOT NULL,
  `customer` VARCHAR(64) NOT NULL,
  `plate` VARCHAR(12) NOT NULL,
  `owner` VARCHAR(64) NOT NULL DEFAULT '',
  `persistent` TINYINT(1) NOT NULL DEFAULT 1,
  `status` VARCHAR(12) NOT NULL,
  `lines` LONGTEXT NOT NULL,
  `subtotal` INT NOT NULL,
  `discount` INT NOT NULL DEFAULT 0,
  `total` INT NOT NULL,
  `commission` INT NOT NULL DEFAULT 0,
  `method` VARCHAR(8) NOT NULL DEFAULT '',
  `expires_at` TIMESTAMP NULL DEFAULT NULL,
  `request_id` VARCHAR(40) NULL,
  `version` INT UNSIGNED NOT NULL DEFAULT 0,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `closed_at` TIMESTAMP NULL,
  UNIQUE KEY `uq_ref` (`ref`),
  KEY `ix_shop_status` (`shop_id`, `status`), KEY `ix_customer` (`customer`), KEY `ix_plate` (`plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_mechanic_invoices` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `ref` VARCHAR(16) NOT NULL,
  `source` VARCHAR(8) NOT NULL,
  `quote_id` BIGINT UNSIGNED NULL,
  `session_id` VARCHAR(40) NOT NULL,
  `shop_id` VARCHAR(32) NOT NULL,
  `customer` VARCHAR(64) NOT NULL,
  `customer_name` VARCHAR(64) NOT NULL DEFAULT '',
  `mechanic` VARCHAR(64) NULL,
  `mechanic_name` VARCHAR(64) NULL,
  `plate` VARCHAR(12) NOT NULL,
  `lines` LONGTEXT NOT NULL,
  `subtotal` INT NOT NULL,
  `discount` INT NOT NULL DEFAULT 0,
  `total` INT NOT NULL,
  `commission` INT NOT NULL DEFAULT 0,
  `society` VARCHAR(32) NULL,
  `method` VARCHAR(8) NOT NULL,
  `billing_ref` VARCHAR(32) NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_ref` (`ref`), KEY `ix_customer` (`customer`), KEY `ix_shop` (`shop_id`), KEY `ix_plate` (`plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_mechanic_ledger` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `request_id` VARCHAR(40) NOT NULL,
  `session_id` VARCHAR(40) NOT NULL DEFAULT '',
  `quote_ref` VARCHAR(16) NULL,
  `shop_id` VARCHAR(32) NOT NULL DEFAULT '',
  `actor` VARCHAR(64) NOT NULL,
  `payer` VARCHAR(64) NOT NULL DEFAULT '',
  `plate` VARCHAR(12) NOT NULL DEFAULT '',
  `owner` VARCHAR(64) NOT NULL DEFAULT '',
  `kind` VARCHAR(16) NOT NULL,
  `cat` VARCHAR(32) NOT NULL DEFAULT '',
  `option_ref` VARCHAR(64) NOT NULL DEFAULT '',
  `amount` INT NOT NULL DEFAULT 0,
  `method` VARCHAR(8) NOT NULL DEFAULT '',
  `build_version` INT UNSIGNED NOT NULL DEFAULT 0,
  `meta` LONGTEXT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_request` (`request_id`),
  KEY `ix_plate` (`plate`), KEY `ix_actor` (`actor`), KEY `ix_session` (`session_id`), KEY `ix_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_mechanic_mechanics` (
  `identifier` VARCHAR(64) NOT NULL PRIMARY KEY,
  `xp` INT UNSIGNED NOT NULL DEFAULT 0,
  `level` TINYINT UNSIGNED NOT NULL DEFAULT 1,
  `installs` INT UNSIGNED NOT NULL DEFAULT 0,
  `xp_day` DATE NULL,
  `xp_today` INT UNSIGNED NOT NULL DEFAULT 0,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_mechanic_refunds` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `identifier` VARCHAR(64) NOT NULL,
  `amount` INT NOT NULL,
  `method` VARCHAR(8) NOT NULL,
  `reason` VARCHAR(32) NOT NULL,
  `request_id` VARCHAR(40) NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `paid_at` TIMESTAMP NULL,
  KEY `ix_identifier_open` (`identifier`, `paid_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_mechanic_payouts` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `society` VARCHAR(32) NOT NULL,
  `amount` INT NOT NULL,
  `request_id` VARCHAR(40) NOT NULL,
  `attempts` INT UNSIGNED NOT NULL DEFAULT 0,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `paid_at` TIMESTAMP NULL,
  KEY `ix_open` (`society`, `paid_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_mechanic_stock` (
  `shop_id` VARCHAR(32) NOT NULL,
  `item` VARCHAR(48) NOT NULL,
  `qty` INT UNSIGNED NOT NULL DEFAULT 0,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`shop_id`, `item`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_mechanic_workorders` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `ref` VARCHAR(16) NOT NULL,
  `shop_id` VARCHAR(32) NOT NULL,
  `mechanic` VARCHAR(64) NOT NULL,
  `customer` VARCHAR(64) NOT NULL,
  `plate` VARCHAR(12) NOT NULL,
  `status` VARCHAR(12) NOT NULL,
  `data` LONGTEXT NOT NULL,
  `total` INT NOT NULL,
  `paid` INT NOT NULL DEFAULT 0,
  `method` VARCHAR(8) NOT NULL,
  `request_id` VARCHAR(40) NOT NULL,
  `expires_at` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `closed_at` TIMESTAMP NULL,
  UNIQUE KEY `uq_ref` (`ref`), KEY `ix_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_mechanic_deliveries` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `shop_id` VARCHAR(32) NOT NULL,
  `ordered_by` VARCHAR(64) NOT NULL,
  `status` VARCHAR(12) NOT NULL,
  `boxes` LONGTEXT NOT NULL,
  `cost` INT NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `closed_at` TIMESTAMP NULL,
  KEY `ix_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- wear: metres driven per part since its last service (owned cars)
CREATE TABLE IF NOT EXISTS `aty_mechanic_wear` (
  `plate` VARCHAR(12) NOT NULL PRIMARY KEY,
  `brakes` INT UNSIGNED NOT NULL DEFAULT 0,
  `clutch` INT UNSIGNED NOT NULL DEFAULT 0,
  `oil` INT UNSIGNED NOT NULL DEFAULT 0,
  `tyres` INT UNSIGNED NOT NULL DEFAULT 0,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- wear per part (schema 6; the table above is only read once to move old rows here)
CREATE TABLE IF NOT EXISTS `aty_mechanic_wear_parts` (
  `plate` VARCHAR(12) NOT NULL,
  `part` VARCHAR(16) NOT NULL,
  `meters` BIGINT UNSIGNED NOT NULL DEFAULT 0,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`plate`, `part`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- lowest job grade per action and shop (tablet → Management → Permissions)
CREATE TABLE IF NOT EXISTS `aty_mechanic_perms` (
  `shop_id` VARCHAR(32) NOT NULL,
  `perm` VARCHAR(16) NOT NULL,
  `grade` INT NOT NULL,
  PRIMARY KEY (`shop_id`, `perm`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- workshops saved with the in-game editor (/mechanic_admin); config/locations.lua is the default
CREATE TABLE IF NOT EXISTS `aty_mechanic_locations` (
  `id` VARCHAR(32) NOT NULL PRIMARY KEY,
  `data` LONGTEXT NOT NULL,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- odometer wound back (server/mileage.lua) and printed inspection reports (server/inspection.lua)
CREATE TABLE IF NOT EXISTS `aty_mechanic_odometer` (
  `plate` VARCHAR(12) NOT NULL PRIMARY KEY,
  `rollback_m` BIGINT UNSIGNED NOT NULL DEFAULT 0,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_mechanic_inspections` (
  `ref` VARCHAR(16) NOT NULL PRIMARY KEY,
  `plate` VARCHAR(12) NOT NULL,
  `data` TEXT NOT NULL,
  `at` TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  KEY `ix_plate` (`plate`, `at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ANPR reads and the fixed cameras placed in game (server/anpr.lua)
CREATE TABLE IF NOT EXISTS `aty_mechanic_anpr` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `plate` VARCHAR(12) NOT NULL,
  `source` VARCHAR(80) NOT NULL,
  `label` VARCHAR(64) NOT NULL DEFAULT '',
  `x` FLOAT NOT NULL, `y` FLOAT NOT NULL, `z` FLOAT NOT NULL,
  `flags` VARCHAR(80) NOT NULL DEFAULT '',
  `at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY `ix_plate` (`plate`, `id`), KEY `ix_at` (`at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- VIN serials, one per registration (server/vin.lua)
CREATE TABLE IF NOT EXISTS `aty_mechanic_vins` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `plate` VARCHAR(12) NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_plate` (`plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- plates pressed with a fake plate kit (plate readers flag them)
CREATE TABLE IF NOT EXISTS `aty_mechanic_fakeplates` (
  `plate` VARCHAR(12) NOT NULL PRIMARY KEY,
  `at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aty_mechanic_anpr_cams` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `label` VARCHAR(64) NOT NULL,
  `x` FLOAT NOT NULL, `y` FLOAT NOT NULL, `z` FLOAT NOT NULL,
  `radius` FLOAT NOT NULL DEFAULT 18
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- nitro fill level per plate (0..100)
CREATE TABLE IF NOT EXISTS `aty_mechanic_nitro` (
  `plate` VARCHAR(12) NOT NULL PRIMARY KEY,
  `level` DECIMAL(5,1) NOT NULL DEFAULT 100,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- campaigns and discount codes (tablet → shop management)
CREATE TABLE IF NOT EXISTS `aty_mechanic_promos` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `shop_id` VARCHAR(32) NOT NULL,
  `kind` VARCHAR(8) NOT NULL,
  `code` VARCHAR(16) NULL,
  `label` VARCHAR(48) NOT NULL,
  `pct` INT NOT NULL DEFAULT 0,
  `amount` INT NOT NULL DEFAULT 0,
  `scope` VARCHAR(255) NOT NULL DEFAULT '',
  `min_total` INT NOT NULL DEFAULT 0,
  `max_uses` INT NULL,
  `uses` INT NOT NULL DEFAULT 0,
  `ends_at` TIMESTAMP NULL DEFAULT NULL,
  `active` TINYINT NOT NULL DEFAULT 1,
  `created_by` VARCHAR(64) NOT NULL DEFAULT '',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY `ix_shop` (`shop_id`, `active`), KEY `ix_code` (`shop_id`, `code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- bought shop levels
CREATE TABLE IF NOT EXISTS `aty_mechanic_shops` (
  `shop_id` VARCHAR(32) NOT NULL PRIMARY KEY,
  `level` INT NOT NULL DEFAULT 1,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Upgrading an older install (schema 7): expiry columns become NULL-able, so the database never
-- moves them to "now" on every update. Harmless on a fresh install; the resource also does it once.
ALTER TABLE `aty_mechanic_quotes` MODIFY `expires_at` TIMESTAMP NULL DEFAULT NULL;
ALTER TABLE `aty_mechanic_workorders` MODIFY `expires_at` TIMESTAMP NULL DEFAULT NULL;
ALTER TABLE `aty_mechanic_promos` MODIFY `ends_at` TIMESTAMP NULL DEFAULT NULL;
INSERT IGNORE INTO `aty_mechanic_meta` (`k`, `v`) VALUES ('expiry_null', '1');
