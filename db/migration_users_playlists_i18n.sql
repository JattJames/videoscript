-- Migration: Users, playlists, video views, languages, translations (run on existing videos DB)
-- Compatible with MySQL 5.5+ / MariaDB

SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Users (site members + admins)
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `email` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `display_name` varchar(100) DEFAULT NULL,
  `role` varchar(20) NOT NULL DEFAULT 'user' COMMENT 'user|admin',
  `status` varchar(20) NOT NULL DEFAULT 'active' COMMENT 'active|suspended',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`),
  KEY `role` (`role`),
  KEY `status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Site users and admins';

-- ----------------------------
-- User profiles (theme, language, extra)
-- ----------------------------
DROP TABLE IF EXISTS `user_profiles`;
CREATE TABLE `user_profiles` (
  `user_id` int(11) NOT NULL,
  `theme_id` int(11) DEFAULT NULL COMMENT 'FK sitethemes.themeid or theme id',
  `language_id` int(11) DEFAULT NULL COMMENT 'FK languages.id',
  `bio` varchar(500) DEFAULT NULL,
  `avatar_url` varchar(500) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  KEY `theme_id` (`theme_id`),
  KEY `language_id` (`language_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='User preferences and profile';

-- ----------------------------
-- User playlists (saved videos)
-- ----------------------------
DROP TABLE IF EXISTS `playlists`;
CREATE TABLE `playlists` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `name` varchar(200) NOT NULL,
  `is_public` tinyint(1) NOT NULL DEFAULT 1,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='User-created playlists';

-- ----------------------------
-- Playlist items (video ref = YouTube ID or internal ID)
-- ----------------------------
DROP TABLE IF EXISTS `playlist_items`;
CREATE TABLE `playlist_items` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `playlist_id` int(11) NOT NULL,
  `video_id` varchar(100) NOT NULL COMMENT 'YouTube video ID or ref',
  `video_title` varchar(500) DEFAULT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `added_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `playlist_id` (`playlist_id`),
  KEY `video_id` (`video_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Videos in a playlist';

-- ----------------------------
-- Video view/clicks (track watches for sort order & stats)
-- ----------------------------
DROP TABLE IF EXISTS `video_views`;
CREATE TABLE `video_views` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `video_id` varchar(100) NOT NULL COMMENT 'YouTube video ID',
  `user_id` int(11) DEFAULT NULL COMMENT 'NULL = anonymous',
  `viewed_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `video_id` (`video_id`),
  KEY `user_id` (`user_id`),
  KEY `viewed_at` (`viewed_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Track video watches for sorting and stats';

-- ----------------------------
-- Tell-a-friend (optional log)
-- ----------------------------
DROP TABLE IF EXISTS `tell_a_friend_log`;
CREATE TABLE `tell_a_friend_log` (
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
-- User category interest (for "interested in" / related)
-- ----------------------------
DROP TABLE IF EXISTS `user_category_interest`;
CREATE TABLE `user_category_interest` (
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
-- Languages (if not already from videos_languages.sql)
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

-- Insert default language if empty
INSERT INTO `languages` (`code`, `name`, `is_default`, `sort_order`, `active`)
SELECT 'en', 'English', 1, 0, 1 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `languages` LIMIT 1);

-- ----------------------------
-- Translations (key-value per language for UI and dynamic text)
-- ----------------------------
DROP TABLE IF EXISTS `translations`;
CREATE TABLE `translations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `language_id` int(11) NOT NULL,
  `key_name` varchar(200) NOT NULL COMMENT 'e.g. nav.home, msg.saved',
  `value` text,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `lang_key` (`language_id`,`key_name`(100)),
  KEY `language_id` (`language_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Translatable strings';

SET FOREIGN_KEY_CHECKS = 1;

-- Optional: make the first user an admin (run after first signup, replace with your email)
-- UPDATE users SET role = 'admin' WHERE email = 'your@email.com' LIMIT 1;
