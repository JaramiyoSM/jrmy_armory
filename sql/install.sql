-- The resource creates this table on start if it is missing, so importing this is
-- optional. It is here for setups that prefer to manage the schema by hand.

CREATE TABLE IF NOT EXISTS `jrmy_armory_access` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `license` VARCHAR(64) NOT NULL,
    `weapons` LONGTEXT NOT NULL,
    `label` VARCHAR(64) DEFAULT NULL,
    `granted_by` VARCHAR(64) DEFAULT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `license` (`license`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
