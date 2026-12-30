-- Add YouTube API quota and usage tracking to apis table.
-- Run this once. youtubeQuotaDaily: 0 = no limit (unlimited key), >0 = max API requests per day.

ALTER TABLE `apis` ADD COLUMN `youtubeQuotaDaily` INT(11) DEFAULT 10000 COMMENT '0 = unlimited';
ALTER TABLE `apis` ADD COLUMN `youtubeUsageCount` INT(11) DEFAULT 0;
ALTER TABLE `apis` ADD COLUMN `youtubeUsageDate` DATE DEFAULT NULL;
