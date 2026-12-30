-- One active video source: youtube | vimeo | dailymotion
-- Safe to re-run: each ALTER is wrapped by the app schema helper.

ALTER TABLE `apis` ADD COLUMN `video_source` VARCHAR(20) NOT NULL DEFAULT 'youtube' COMMENT 'youtube | vimeo | dailymotion';
ALTER TABLE `apis` ADD COLUMN `vimeoAPI` VARCHAR(255) DEFAULT NULL COMMENT 'Vimeo access token';
ALTER TABLE `apis` ADD COLUMN `dailymotionAPI` VARCHAR(255) DEFAULT NULL COMMENT 'Dailymotion API key';

UPDATE `apis` SET `video_source` = 'youtube' WHERE `video_source` IS NULL OR TRIM(`video_source`) = '';
