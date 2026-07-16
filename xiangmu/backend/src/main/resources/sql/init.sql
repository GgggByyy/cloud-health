-- 家庭健康管家数据库初始化脚本
-- Database: health_family

CREATE DATABASE IF NOT EXISTS health_family DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE health_family;

-- 用户表
CREATE TABLE IF NOT EXISTS `user` (
    `user_id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '用户ID',
    `username` VARCHAR(50) NOT NULL COMMENT '用户名',
    `password` VARCHAR(255) NOT NULL COMMENT 'BCrypt加密密码',
    `phone` VARCHAR(20) DEFAULT NULL COMMENT '手机号',
    `nickname` VARCHAR(50) DEFAULT NULL COMMENT '昵称',
    `gender` TINYINT DEFAULT 0 COMMENT '性别: 0未知/1男/2女',
    `age` INT DEFAULT NULL COMMENT '年龄',
    `height` DECIMAL(5,1) DEFAULT NULL COMMENT '身高cm',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`user_id`),
    UNIQUE KEY `uk_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- 家庭成员表
CREATE TABLE IF NOT EXISTS `family_member` (
    `member_id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '成员ID',
    `user_id` BIGINT NOT NULL COMMENT '所属用户ID',
    `name` VARCHAR(50) NOT NULL COMMENT '姓名',
    `gender` TINYINT DEFAULT 0 COMMENT '性别: 0未知/1男/2女',
    `age` INT DEFAULT NULL COMMENT '年龄',
    `relation` VARCHAR(20) DEFAULT NULL COMMENT '关系',
    `chronic_disease` VARCHAR(200) DEFAULT NULL COMMENT '慢性病',
    PRIMARY KEY (`member_id`),
    KEY `idx_user_id` (`user_id`),
    CONSTRAINT `fk_member_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='家庭成员表';

-- 健康记录表
CREATE TABLE IF NOT EXISTS `health_record` (
    `record_id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '记录ID',
    `member_id` BIGINT NOT NULL COMMENT '所属成员ID',
    `record_type` VARCHAR(20) NOT NULL COMMENT '记录类型: blood_pressure/blood_sugar/body_fat',
    `value1` DECIMAL(8,2) NOT NULL COMMENT '收缩压/空腹血糖/体重kg',
    `value2` DECIMAL(8,2) DEFAULT NULL COMMENT '舒张压/餐后血糖/体脂率%',
    `record_time` DATETIME NOT NULL COMMENT '记录时间',
    `note` VARCHAR(500) DEFAULT NULL COMMENT '备注',
    PRIMARY KEY (`record_id`),
    KEY `idx_member_type_time` (`member_id`, `record_type`, `record_time`),
    CONSTRAINT `fk_record_member` FOREIGN KEY (`member_id`) REFERENCES `family_member` (`member_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='健康记录表';

-- 预警记录表
CREATE TABLE IF NOT EXISTS `alert_record` (
    `alert_id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '预警ID',
    `member_id` BIGINT NOT NULL COMMENT '所属成员ID',
    `record_id` BIGINT DEFAULT NULL COMMENT '关联记录ID',
    `alert_type` VARCHAR(30) NOT NULL COMMENT '预警类型: high/low/abnormal',
    `alert_level` VARCHAR(10) NOT NULL COMMENT '预警等级: low/medium/high',
    `alert_message` VARCHAR(500) NOT NULL COMMENT '预警消息',
    `is_read` TINYINT DEFAULT 0 COMMENT '是否已读: 0未读/1已读',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`alert_id`),
    KEY `idx_member_id` (`member_id`),
    KEY `idx_record_id` (`record_id`),
    CONSTRAINT `fk_alert_member` FOREIGN KEY (`member_id`) REFERENCES `family_member` (`member_id`) ON DELETE CASCADE,
    CONSTRAINT `fk_alert_record` FOREIGN KEY (`record_id`) REFERENCES `health_record` (`record_id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='预警记录表';

-- 共享权限表
CREATE TABLE IF NOT EXISTS `share_permission` (
    `share_id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '共享ID',
    `owner_user_id` BIGINT NOT NULL COMMENT '数据所有者用户ID',
    `target_user_id` BIGINT NOT NULL COMMENT '被授权用户ID',
    `member_id` BIGINT NOT NULL COMMENT '共享成员ID',
    `permission_type` VARCHAR(10) NOT NULL COMMENT '权限类型: read/edit',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`share_id`),
    UNIQUE KEY `uk_share` (`owner_user_id`, `target_user_id`, `member_id`),
    KEY `idx_owner_user_id` (`owner_user_id`),
    KEY `idx_target_user_id` (`target_user_id`),
    CONSTRAINT `fk_share_owner` FOREIGN KEY (`owner_user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE,
    CONSTRAINT `fk_share_target` FOREIGN KEY (`target_user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE,
    CONSTRAINT `fk_share_member` FOREIGN KEY (`member_id`) REFERENCES `family_member` (`member_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='共享权限表';
