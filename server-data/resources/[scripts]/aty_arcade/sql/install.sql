-- aty_arcade schema (spec section 8): 9 tables, all CREATE TABLE IF NOT EXISTS.
-- This file always holds the CURRENT schema (version 2). A fresh install gets it as is; an older
-- installation is brought up to date by the migrations in server/db.lua, which must mirror every
-- change made here.
--
-- You do NOT have to run this by hand: server/db.lua reads this file on every boot, runs each
-- statement through aty_lib (Modules.ExecuteSql, any supported SQL driver) and records
-- aty_arcade_meta.schema_version. Run it manually only if you prefer to manage the schema yourself.
-- Keep the file simple for that parser: statements end with a semicolon and a semicolon never
-- appears inside a comment or a string.

CREATE TABLE IF NOT EXISTS `aty_arcade_meta` (
  `k` VARCHAR(32) NOT NULL PRIMARY KEY,
  `v` VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `aty_arcade_venues` (
  `id`         INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `name`       VARCHAR(64) NOT NULL,
  `owner`      VARCHAR(64) NULL,            -- identifier (player venue) or NULL
  `society`    VARCHAR(64) NULL,            -- job/society account (Modules.AddSocietyMoney)
  `x` FLOAT NOT NULL, `y` FLOAT NOT NULL, `z` FLOAT NOT NULL, `radius` FLOAT NOT NULL DEFAULT 30,
  `bucket`     INT NOT NULL DEFAULT 0,
  `settings`   LONGTEXT NULL,               -- JSON: blip, job, minGrade, business (ownerName, basePrice, invested, boughtAt)
  `price`      INT NOT NULL DEFAULT 0,      -- business: the sale price (0 = not for sale: a society venue)
  `balance`    BIGINT NOT NULL DEFAULT 0,   -- business: the till
  `staff`      LONGTEXT NULL,               -- business: JSON [{ identifier, name, role }]
  `stock`      LONGTEXT NULL,               -- business: JSON { item = count }, the prize counter's stock
  `created_at` INT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `aty_arcade_machines` (
  `id`         INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `type`       VARCHAR(24) NOT NULL,
  `model`      VARCHAR(64) NOT NULL,
  `x` FLOAT NOT NULL, `y` FLOAT NOT NULL, `z` FLOAT NOT NULL, `heading` FLOAT NOT NULL DEFAULT 0,
  `bucket`     INT NOT NULL DEFAULT 0,
  `source`     VARCHAR(12) NOT NULL,        -- 'config' | 'placed' | 'creator' | 'world' | 'api'
  `config_key` VARCHAR(64) NULL,            -- Config.StaticMachines key (unique)
  `owner`      VARCHAR(64) NULL,            -- identifier of the player who placed it
  `venue_id`   INT NULL,
  `settings`   LONGTEXT NULL,               -- JSON: price, payoutEvery, enabled, label
  `stock`      LONGTEXT NULL,               -- JSON: { [prizeKey] = n }
  `pile`       LONGTEXT NULL,               -- JSON: validated plush layout (claw)
  `earnings`   INT NOT NULL DEFAULT 0,
  `created_at` INT NOT NULL,
  `updated_at` INT NOT NULL,
  UNIQUE KEY `uk_config` (`config_key`),
  KEY `idx_owner` (`owner`),
  KEY `idx_venue` (`venue_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `aty_arcade_counters` (
  `machine_id`      INT NOT NULL PRIMARY KEY,
  `plays`           INT NOT NULL DEFAULT 0,
  `wins`            INT NOT NULL DEFAULT 0,
  `plays_since_win` INT NOT NULL DEFAULT 0,
  `next_strong_at`  INT NOT NULL DEFAULT 0,
  `revenue`         INT NOT NULL DEFAULT 0,   -- total fees (currency normalized to cash value)
  `payout_value`    INT NOT NULL DEFAULT 0    -- value of the prizes given
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `aty_arcade_wallets` (
  `identifier` VARCHAR(64) NOT NULL PRIMARY KEY,
  `tokens`     INT NOT NULL DEFAULT 0,
  `tickets`    INT NOT NULL DEFAULT 0,
  `updated_at` INT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `aty_arcade_sessions` (
  `id`          CHAR(32) NOT NULL PRIMARY KEY, -- session token (idempotency key)
  `machine_id`  INT NOT NULL,
  `identifier`  VARCHAR(64) NOT NULL,
  `type`        VARCHAR(24) NOT NULL,
  `method`      VARCHAR(8) NOT NULL,           -- 'token' | 'cash' | 'bank' | 'free'
  `cost`        INT NOT NULL DEFAULT 0,
  `state`       VARCHAR(10) NOT NULL,          -- 'open' | 'resolved' | 'rewarded' | 'void' | 'refunded'
  `outcome`     LONGTEXT NULL,                 -- JSON (claw outcome, score)
  `reward`      LONGTEXT NULL,                 -- JSON { item, count, tickets }
  `created_at`  INT NOT NULL,
  `resolved_at` INT NULL,
  KEY `idx_ident` (`identifier`),
  KEY `idx_state` (`state`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `aty_arcade_pending` (
  `id`         INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `identifier` VARCHAR(64) NOT NULL,
  `session_id` CHAR(32) NOT NULL DEFAULT '',   -- token of the session that earned it (never empty in practice)
  `item`       VARCHAR(64) NOT NULL DEFAULT '', -- empty = a tickets-only entry
  `count`      INT NOT NULL DEFAULT 1,
  `metadata`   LONGTEXT NULL,
  `tickets`    INT NOT NULL DEFAULT 0,
  `reason`     VARCHAR(24) NOT NULL,           -- 'inventory_full' | 'offline' | 'pickup_refund'
  `created_at` INT NOT NULL,
  UNIQUE KEY `uk_session_item` (`session_id`, `item`), -- one entry per session and item (idempotent reward), so both are NOT NULL: a unique key does not cover NULLs
  KEY `idx_ident` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Leaderboards: one row per player and board (machine type + cabinet game). The best (a total for a `sum` board) of all time,
-- of the week `week` and of the day `day` (local calendar day numbers); a row of an older day / week reads as 0 for that period.
CREATE TABLE IF NOT EXISTS `aty_arcade_board` (
  `type`       VARCHAR(24) NOT NULL,
  `game`       VARCHAR(32) NOT NULL DEFAULT '', -- cabinet game key, empty for machines without one
  `identifier` VARCHAR(64) NOT NULL,
  `name`       VARCHAR(64) NOT NULL,
  `best_all`   INT NOT NULL DEFAULT 0,
  `best_week`  INT NOT NULL DEFAULT 0,
  `week`       INT NOT NULL DEFAULT 0,
  `best_day`   INT NOT NULL DEFAULT 0,
  `day`        INT NOT NULL DEFAULT 0,
  `updated_at` INT NOT NULL,
  PRIMARY KEY (`type`, `game`, `identifier`),
  KEY `idx_all` (`type`, `game`, `best_all`),
  KEY `idx_week` (`type`, `game`, `week`, `best_week`),
  KEY `idx_day` (`type`, `game`, `day`, `best_day`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `aty_arcade_ledger` (
  `id`         INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `identifier` VARCHAR(64) NOT NULL,
  `kind`       VARCHAR(16) NOT NULL,           -- 'redeem' | 'kiosk' | 'withdraw' | 'restock' | 'admin'
  `ref`        VARCHAR(64) NULL,
  `tokens`     INT NOT NULL DEFAULT 0,
  `tickets`    INT NOT NULL DEFAULT 0,
  `money`      INT NOT NULL DEFAULT 0,
  `created_at` INT NOT NULL,
  KEY `idx_ident` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
