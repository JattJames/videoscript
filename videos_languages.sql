-- Add language support (run this on an existing database; add language records later)
SET FOREIGN_KEY_CHECKS=0;

-- Languages table
DROP TABLE IF EXISTS `languages`;
CREATE TABLE `languages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `code` varchar(10) NOT NULL COMMENT 'e.g. en, es, fr',
  `name` varchar(100) NOT NULL COMMENT 'Display name',
  `is_default` tinyint(1) NOT NULL DEFAULT 0 COMMENT '1 = default site language',
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='Site languages; add records later';

-- Default language on site settings
ALTER TABLE `websitesettings` ADD COLUMN `language_id` int(11) DEFAULT NULL COMMENT 'FK languages.id; default site language';

-- Optional: for future translated content (ignore errors if columns already exist)
ALTER TABLE `categories` ADD COLUMN `language_id` int(11) DEFAULT NULL COMMENT 'FK languages.id; NULL = all languages';
ALTER TABLE `subcategories` ADD COLUMN `language_id` int(11) DEFAULT NULL COMMENT 'FK languages.id; NULL = all languages';
ALTER TABLE `tagging` ADD COLUMN `language_id` int(11) DEFAULT NULL COMMENT 'FK languages.id; NULL = all languages';
ALTER TABLE `displaysettings` ADD COLUMN `language_id` int(11) DEFAULT NULL COMMENT 'FK languages.id; NULL = all languages';

SET FOREIGN_KEY_CHECKS=1;
