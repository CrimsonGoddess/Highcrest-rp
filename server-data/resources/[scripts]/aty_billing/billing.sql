-- aty_billing schema
--
-- Note: the UI shows amounts with cents, so amount columns are DECIMAL(12,2).
-- `amount` is the principal EXCLUDING VAT; what the receiver pays = amount + vat + interest.

CREATE TABLE IF NOT EXISTS `aty_billing_invoices` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `ref` VARCHAR(16) NOT NULL,
    `type` VARCHAR(16) NOT NULL DEFAULT 'personal', -- personal | society

    `author_identifier` VARCHAR(64) NOT NULL,
    `author_name` VARCHAR(96) NOT NULL,
    `receiver_identifier` VARCHAR(64) NOT NULL,
    `receiver_name` VARCHAR(96) NOT NULL,

    `society` VARCHAR(48) DEFAULT NULL,
    `society_name` VARCHAR(96) DEFAULT NULL,

    `description` VARCHAR(160) NOT NULL,
    -- No DEFAULT on TEXT/LONGTEXT: some MySQL versions reject a default on BLOB/TEXT
    -- columns. NULL is already the implicit default.
    `notes` TEXT,
    `items` LONGTEXT, -- JSON: [{ name, qty, price }]

    `amount` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    `vat` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    `fee` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    `interest` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    -- Sum of partial payments. Remaining debt = amount + vat + interest - paid_amount
    `paid_amount` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,

    `status` VARCHAR(16) NOT NULL DEFAULT 'pending',
    -- pending | accepted | declined | paid | overdue | cancelled

    `design` VARCHAR(16) NOT NULL DEFAULT 'modern',
    `signature` VARCHAR(255) DEFAULT NULL, -- URL only, not base64

    `sent_date` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `due_date` DATETIME NOT NULL,
    `paid_date` DATETIME DEFAULT NULL,

    PRIMARY KEY (`id`),
    UNIQUE KEY `uniq_ref` (`ref`),
    INDEX `idx_receiver` (`receiver_identifier`),
    INDEX `idx_author` (`author_identifier`),
    INDEX `idx_status` (`status`),
    INDEX `idx_society` (`society`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

CREATE TABLE IF NOT EXISTS `aty_billing_templates` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `society` VARCHAR(48) NOT NULL,
    `label` VARCHAR(64) NOT NULL,
    `amount` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    `description` VARCHAR(160) DEFAULT NULL,
    PRIMARY KEY (`id`),
    INDEX `idx_society` (`society`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Company details edited from the Business screen. If no row exists, the defaults
-- from Config.Societies are used.
CREATE TABLE IF NOT EXISTS `aty_billing_societies` (
    `society` VARCHAR(48) NOT NULL,
    `display_name` VARCHAR(96) DEFAULT NULL,
    `address` VARCHAR(160) DEFAULT NULL,
    `logo` VARCHAR(255) DEFAULT NULL,
    PRIMARY KEY (`society`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Receivables from invoices paid while the owner was offline. Deposited into the
-- owner's bank on login, then the row is deleted; otherwise the money would be lost.
CREATE TABLE IF NOT EXISTS `aty_billing_payouts` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64) NOT NULL,
    `amount` DECIMAL(12, 2) NOT NULL,
    `ref` VARCHAR(16) DEFAULT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_identifier` (`identifier`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Partial payment ledger --------------------------------------------------------
-- Each instalment is its own row. The invoice's `paid_amount` is their sum. Both are
-- stored because computing the total with SUM() per row would add one more query
-- per invoice on the list screen.
CREATE TABLE IF NOT EXISTS `aty_billing_payments` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `invoice_id` INT NOT NULL,
    `payer_identifier` VARCHAR(64) NOT NULL,
    `payer_name` VARCHAR(96) NOT NULL,
    `amount` DECIMAL(12, 2) NOT NULL,
    `method` VARCHAR(8) NOT NULL DEFAULT 'bank', -- bank | cash
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (`id`),
    INDEX `idx_invoice` (`invoice_id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Recurring invoice plans---------------------------------------------------
-- Rent, dues, subscriptions. When `next_run` arrives the sweep issues the invoice
-- and advances the period. The receiver is stored by permanent identifier so the
-- plan also works for offline players.
CREATE TABLE IF NOT EXISTS `aty_billing_recurring` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `label` VARCHAR(96) NOT NULL DEFAULT '',

    `receiver_identifier` VARCHAR(64) NOT NULL,
    `receiver_name` VARCHAR(96) NOT NULL,

    `society` VARCHAR(48) DEFAULT NULL,
    `author_name` VARCHAR(96) NOT NULL,

    `description` VARCHAR(160) NOT NULL,
    `notes` TEXT,
    `items` LONGTEXT,
    `amount` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,

    `vat_enabled` TINYINT(1) NOT NULL DEFAULT 0,
    `auto_accept` TINYINT(1) NOT NULL DEFAULT 1,
    `due_days` INT NOT NULL DEFAULT 3,
    `design` VARCHAR(16) NOT NULL DEFAULT 'modern',

    `interval_minutes` INT NOT NULL,
    `next_run` DATETIME NOT NULL,
    `last_run` DATETIME DEFAULT NULL,
    `run_count` INT NOT NULL DEFAULT 0,
    `max_runs` INT DEFAULT NULL, -- NULL = unlimited

    `active` TINYINT(1) NOT NULL DEFAULT 1,
    `source` VARCHAR(64) NOT NULL DEFAULT '', -- resource that created the plan (traceability)
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (`id`),
    INDEX `idx_due` (`active`, `next_run`),
    INDEX `idx_receiver` (`receiver_identifier`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Enforcement state -------------------------------------------------------------
-- One row per player. Stored so stage changes can be detected: in memory, every
-- resource restart would replay all events and listening scripts would apply the
-- same penalty again.
CREATE TABLE IF NOT EXISTS `aty_billing_enforcement` (
    `identifier` VARCHAR(64) NOT NULL,
    `stage` VARCHAR(24) NOT NULL DEFAULT '',
    `stage_index` INT NOT NULL DEFAULT 0,
    `debt` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    `overdue_days` INT NOT NULL DEFAULT 0,
    `last_garnish` DATETIME DEFAULT NULL,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (`identifier`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Per-company grade permissions. Edited from Business > Permissions by the boss (or
-- anyone with the `permissions` capability). If no row exists, Config.Permissions applies.
-- min_grade: lowest grade required for this capability; 999 = nobody.
CREATE TABLE IF NOT EXISTS `aty_billing_grade_perms` (
    `society` VARCHAR(48) NOT NULL,
    `capability` VARCHAR(24) NOT NULL,
    `min_grade` INT NOT NULL,
    PRIMARY KEY (`society`, `capability`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Billing licence applications. A licence is the holder's latest approved row.
-- kind: personal (holder = character identifier) | society (holder = society name)
-- status: pending | approved | rejected | revoked
CREATE TABLE IF NOT EXISTS `aty_billing_licenses` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `kind` VARCHAR(16) NOT NULL,
    `holder` VARCHAR(64) NOT NULL,
    `holder_name` VARCHAR(96) NOT NULL,
    `applicant_identifier` VARCHAR(64) NOT NULL,
    `applicant_name` VARCHAR(96) NOT NULL,
    `reason` VARCHAR(400) NOT NULL,
    `status` VARCHAR(16) NOT NULL DEFAULT 'pending',
    `reviewer_name` VARCHAR(96) DEFAULT NULL,
    `review_note` VARCHAR(240) DEFAULT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `reviewed_at` DATETIME DEFAULT NULL,
    PRIMARY KEY (`id`),
    INDEX `idx_holder` (`kind`, `holder`),
    INDEX `idx_status` (`status`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Forged invoices (Config.Forgery). The item carries only `token`; everything else
-- lives here. status: held | sold | claimed | paid | caught | void
CREATE TABLE IF NOT EXISTS `aty_billing_forgeries` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `token` VARCHAR(24) NOT NULL,
    `ref` VARCHAR(16) NOT NULL,
    `cloned` TINYINT(1) NOT NULL DEFAULT 0,
    `society` VARCHAR(48) NOT NULL,
    `society_name` VARCHAR(96) NOT NULL,
    `description` VARCHAR(160) NOT NULL,
    `amount` DECIMAL(12, 2) NOT NULL,
    `quality` INT NOT NULL,
    `forger_identifier` VARCHAR(64) NOT NULL,
    `forger_name` VARCHAR(96) NOT NULL,
    `method` VARCHAR(16) NOT NULL DEFAULT 'workshop',
    `status` VARCHAR(16) NOT NULL DEFAULT 'held',
    `channel` VARCHAR(16) DEFAULT NULL,
    `payout` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    `cashed_by` VARCHAR(64) DEFAULT NULL,
    `cashed_name` VARCHAR(96) DEFAULT NULL,
    `flagged_by` VARCHAR(96) DEFAULT NULL,
    `reported` TINYINT(1) NOT NULL DEFAULT 0,
    `lab_result` VARCHAR(16) DEFAULT NULL,
    `lab_by` VARCHAR(96) DEFAULT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `claimed_at` DATETIME DEFAULT NULL,
    `claim_due` DATETIME DEFAULT NULL,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uniq_token` (`token`),
    INDEX `idx_status` (`status`),
    INDEX `idx_forger` (`forger_identifier`),
    INDEX `idx_ref` (`ref`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- Billing suspensions: police take away the right to issue invoices.
-- kind: personal (holder = character identifier) | society (holder = society name)
-- Active while lifted_at IS NULL and (until_at IS NULL or in the future).
CREATE TABLE IF NOT EXISTS `aty_billing_suspensions` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `kind` VARCHAR(16) NOT NULL,
    `holder` VARCHAR(64) NOT NULL,
    `holder_name` VARCHAR(96) NOT NULL,
    `reason` VARCHAR(200) NOT NULL,
    `by_identifier` VARCHAR(64) NOT NULL,
    `by_name` VARCHAR(96) NOT NULL,
    `until_at` DATETIME DEFAULT NULL,
    `lifted_at` DATETIME DEFAULT NULL,
    `lifted_by` VARCHAR(96) DEFAULT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_holder` (`kind`, `holder`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
