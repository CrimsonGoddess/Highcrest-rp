-- aty_fingerprint/aty_fingerprint.sql (aty pack, added 2026-11-21). Collation set to utf8mb4_unicode_ci to match players.
CREATE TABLE IF NOT EXISTS `aty_fingerprint` (
  `citizenid` varchar(50) NOT NULL,
  `name` varchar(50) DEFAULT NULL,
  `surname` varchar(50) DEFAULT NULL,
  `birthdate` varchar(50) DEFAULT NULL,
  `gender` varchar(50) DEFAULT NULL,
  `nationality` varchar(50) DEFAULT NULL,
  `photo` longtext DEFAULT NULL,
  PRIMARY KEY (`citizenid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
