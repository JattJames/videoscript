-- Add tables for user profiles, playlists, video views, and i18n.
-- Does NOT touch your existing users table. user_id = users.ID in all new tables.
-- Run this on your videos database (MySQL/MariaDB).

SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- User profiles (theme, language, bio) — user_id = users.ID
-- ----------------------------
CREATE TABLE IF NOT EXISTS `user_profiles` (
  `user_id` int(11) NOT NULL,
  `theme_id` int(11) DEFAULT NULL COMMENT 'FK sitethemes.themeid',
  `language_id` int(11) DEFAULT NULL COMMENT 'FK languages.id',
  `bio` varchar(500) DEFAULT NULL,
  `avatar_url` varchar(500) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  KEY `theme_id` (`theme_id`),
  KEY `language_id` (`language_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='User preferences; user_id = users.ID';

-- ----------------------------
-- User playlists
-- ----------------------------
CREATE TABLE IF NOT EXISTS `playlists` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL COMMENT 'users.ID',
  `name` varchar(200) NOT NULL,
  `is_public` tinyint(1) NOT NULL DEFAULT 1,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- Playlist items (videos in a playlist)
-- ----------------------------
CREATE TABLE IF NOT EXISTS `playlist_items` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `playlist_id` int(11) NOT NULL,
  `video_id` varchar(100) NOT NULL,
  `video_title` varchar(500) DEFAULT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `added_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `playlist_id` (`playlist_id`),
  KEY `video_id` (`video_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- Video view counts (track watches)
-- ----------------------------
CREATE TABLE IF NOT EXISTS `video_views` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `video_id` varchar(100) NOT NULL,
  `user_id` int(11) DEFAULT NULL COMMENT 'users.ID or NULL for anonymous',
  `viewed_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `video_id` (`video_id`),
  KEY `user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- Tell-a-friend log
-- ----------------------------
CREATE TABLE IF NOT EXISTS `tell_a_friend_log` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `video_id` varchar(100) NOT NULL,
  `friend_email` varchar(255) NOT NULL,
  `sent_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `video_id` (`video_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- User category interest (optional, for related videos)
-- ----------------------------
CREATE TABLE IF NOT EXISTS `user_category_interest` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `category_name` varchar(200) NOT NULL,
  `score` int(11) NOT NULL DEFAULT 1,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_category` (`user_id`,`category_name`(100)),
  KEY `user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- Languages (for i18n)
-- ----------------------------
CREATE TABLE IF NOT EXISTS `languages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `code` varchar(10) NOT NULL,
  `name` varchar(100) NOT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `languages` (`code`, `name`, `is_default`, `sort_order`, `active`)
SELECT 'en', 'English', 1, 0, 1 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `languages` LIMIT 1);

-- ----------------------------
-- Translations (key-value per language)
-- ----------------------------
CREATE TABLE IF NOT EXISTS `translations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `language_id` int(11) NOT NULL,
  `key_name` varchar(200) NOT NULL,
  `value` text,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `lang_key` (`language_id`,`key_name`(100)),
  KEY `language_id` (`language_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

SET FOREIGN_KEY_CHECKS = 1;

-- Add bio to existing users table (run once; ignore error if column already exists)
ALTER TABLE `users` ADD COLUMN `bio` VARCHAR(500) DEFAULT NULL;

-- Light/Dark theme records for day/night (sitethemes)
INSERT INTO sitethemes (themename, themeddefault) SELECT 'Light', '0' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM sitethemes WHERE LOWER(TRIM(themename)) = 'light' LIMIT 1);
INSERT INTO sitethemes (themename, themeddefault) SELECT 'Dark', '0' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM sitethemes WHERE LOWER(TRIM(themename)) = 'dark' LIMIT 1);

-- ----------------------------
-- Video ratings (one vote per user per video, logged-in users only)
-- ----------------------------
CREATE TABLE IF NOT EXISTS `video_ratings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `video_id` varchar(100) NOT NULL,
  `user_id` int(11) NOT NULL COMMENT 'users.ID',
  `rating` tinyint(1) NOT NULL COMMENT '1-5',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_video` (`user_id`,`video_id`),
  KEY `video_id` (`video_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Password reset (forgot password flow)
ALTER TABLE `users` ADD COLUMN `reset_token` VARCHAR(64) DEFAULT NULL;
ALTER TABLE `users` ADD COLUMN `reset_expires` DATETIME DEFAULT NULL;
