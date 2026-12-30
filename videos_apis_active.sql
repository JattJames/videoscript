-- Add active flag and optional label for multiple YouTube API keys.
-- Only one row should have active = 1 at a time (enforced in app).
-- active = 0: key disabled; active = 1: this key is used for API calls.
-- Run after videos_apis_quota.sql if you use quota columns.

ALTER TABLE `apis` ADD COLUMN `active` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = use this key; only one row should be 1';
ALTER TABLE `apis` ADD COLUMN `api_label` VARCHAR(100) DEFAULT NULL COMMENT 'Optional label e.g. Primary, Backup';

-- Ensure existing single row is active so current behavior is unchanged
UPDATE `apis` SET `active` = 1 WHERE ID = 1 LIMIT 1;
