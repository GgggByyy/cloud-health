-- ============================================================
-- 家庭健康管家 - 重置测试数据脚本
-- 清除所有数据并重新插入，使用显式ID确保关联正确
-- 使用方法: mysql -u root -p health_family < reset_test_data.sql
-- ============================================================

USE health_family;

-- 关闭外键检查，允许TRUNCATE
SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE `share_permission`;
TRUNCATE TABLE `alert_record`;
TRUNCATE TABLE `health_record`;
TRUNCATE TABLE `family_member`;
TRUNCATE TABLE `user`;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- 1. 用户（密码均为 "123456" 的BCrypt哈希）
-- ============================================================
INSERT INTO `user` (`user_id`, `username`, `password`, `phone`, `nickname`, `gender`, `age`, `height`) VALUES
(1, 'test',    '$2a$10$LfJpYRJDCRQSn2BN7F8WSuF/P9UccgXqdS8uSUe5vsE50iSKIvF96', '13800138000', '测试用户', 1, 35, 175.0),
(2, 'zhangsan', '$2a$10$LfJpYRJDCRQSn2BN7F8WSuF/P9UccgXqdS8uSUe5vsE50iSKIvF96', '13800138001', '张三',      1, 35, 175.0),
(3, 'lisi',     '$2a$10$LfJpYRJDCRQSn2BN7F8WSuF/P9UccgXqdS8uSUe5vsE50iSKIvF96', '13800138002', '李四',      1, 42, 170.0),
(4, 'wangwu',   '$2a$10$LfJpYRJDCRQSn2BN7F8WSuF/P9UccgXqdS8uSUe5vsE50iSKIvF96', '13800138003', '王五',      1, 28, 180.0),
(5, 'zhaoliu',  '$2a$10$LfJpYRJDCRQSn2BN7F8WSuF/P9UccgXqdS8uSUe5vsE50iSKIvF96', '13800138004', '赵六',      2, 30, 162.0),
(6, 'sunqi',    '$2a$10$LfJpYRJDCRQSn2BN7F8WSuF/P9UccgXqdS8uSUe5vsE50iSKIvF96', '13800138005', '孙七',      2, 58, 158.0);

-- ============================================================
-- 2. 家庭成员
-- ============================================================

-- test用户（user_id=1）的家庭
INSERT INTO `family_member` (`member_id`, `user_id`, `name`, `gender`, `age`, `relation`, `chronic_disease`) VALUES
(1,  1, '测试本人', 1, 35, '本人',  NULL),
(2,  1, '张建国',   1, 65, '父亲',  '高血压, 糖尿病'),
(3,  1, '王秀英',   2, 62, '母亲',  '高血压'),
(4,  1, '张小美',   2, 8,  '女儿',  NULL);

-- 张三（user_id=2）的家庭
INSERT INTO `family_member` (`member_id`, `user_id`, `name`, `gender`, `age`, `relation`, `chronic_disease`) VALUES
(5,  2, '张三本人', 1, 35, '本人', NULL),
(6,  2, '张父',     1, 68, '父亲', '高血压, 冠心病'),
(7,  2, '张母',     2, 65, '母亲', NULL),
(8,  2, '张小明',   1, 10, '儿子', NULL);

-- 李四（user_id=3）的家庭
INSERT INTO `family_member` (`member_id`, `user_id`, `name`, `gender`, `age`, `relation`, `chronic_disease`) VALUES
(9,  3, '李四本人', 1, 42, '本人', '高血脂'),
(10, 3, '李母',     2, 70, '母亲', '高血压');

-- 王五（user_id=4）的家庭
INSERT INTO `family_member` (`member_id`, `user_id`, `name`, `gender`, `age`, `relation`, `chronic_disease`) VALUES
(11, 4, '王五本人', 1, 28, '本人', NULL);

-- 赵六（user_id=5）的家庭
INSERT INTO `family_member` (`member_id`, `user_id`, `name`, `gender`, `age`, `relation`, `chronic_disease`) VALUES
(12, 5, '赵六本人', 2, 30, '本人', NULL),
(13, 5, '赵小宝',   1, 3,  '儿子', NULL);

-- 孙七（user_id=6）的家庭
INSERT INTO `family_member` (`member_id`, `user_id`, `name`, `gender`, `age`, `relation`, `chronic_disease`) VALUES
(14, 6, '孙七本人', 2, 58, '本人', '高血压, 糖尿病'),
(15, 6, '孙爷爷',   1, 80, '父亲', '高血压, 糖尿病, 冠心病');

-- ============================================================
-- 3. 健康记录（过去30天，含正常和异常值）
-- ============================================================

-- ── 测试本人（member_id=1）血压+体脂 ──
INSERT INTO `health_record` (`member_id`, `record_type`, `value1`, `value2`, `record_time`, `note`) VALUES
(1, 'blood_pressure', 125.00, 82.00, DATE_SUB(NOW(), INTERVAL 1 DAY),  '正常'),
(1, 'blood_pressure', 118.00, 76.00, DATE_SUB(NOW(), INTERVAL 3 DAY),  '正常'),
(1, 'blood_pressure', 132.00, 86.00, DATE_SUB(NOW(), INTERVAL 5 DAY),  '低危'),
(1, 'blood_pressure', 120.00, 78.00, DATE_SUB(NOW(), INTERVAL 8 DAY),  '正常'),
(1, 'blood_pressure', 128.00, 80.00, DATE_SUB(NOW(), INTERVAL 14 DAY), '正常'),
(1, 'body_fat', 78.00, 22.00, DATE_SUB(NOW(), INTERVAL 2 DAY),  '正常'),
(1, 'body_fat', 80.00, 26.00, DATE_SUB(NOW(), INTERVAL 7 DAY),  '体脂偏高'),
(1, 'body_fat', 77.00, 21.00, DATE_SUB(NOW(), INTERVAL 15 DAY), '正常');

-- ── 张建国（member_id=2）血压+血糖（高血压+糖尿病患者） ──
INSERT INTO `health_record` (`member_id`, `record_type`, `value1`, `value2`, `record_time`, `note`) VALUES
(2, 'blood_pressure', 145.00, 92.00,  DATE_SUB(NOW(), INTERVAL 1 DAY),  '早晨测量'),
(2, 'blood_pressure', 135.00, 85.00,  DATE_SUB(NOW(), INTERVAL 2 DAY),  '下午测量'),
(2, 'blood_pressure', 182.00, 105.00, DATE_SUB(NOW(), INTERVAL 3 DAY),  '头晕，收缩压异常偏高'),
(2, 'blood_pressure', 128.00, 82.00,  DATE_SUB(NOW(), INTERVAL 5 DAY),  '正常'),
(2, 'blood_pressure', 150.00, 95.00,  DATE_SUB(NOW(), INTERVAL 7 DAY),  '饮酒后测量'),
(2, 'blood_pressure', 138.00, 88.00,  DATE_SUB(NOW(), INTERVAL 10 DAY), '晨起空腹'),
(2, 'blood_pressure', 120.00, 78.00,  DATE_SUB(NOW(), INTERVAL 14 DAY), '正常'),
(2, 'blood_pressure', 160.00, 100.00, DATE_SUB(NOW(), INTERVAL 20 DAY), '情绪激动后'),
(2, 'blood_pressure', 175.00, 108.00, DATE_SUB(NOW(), INTERVAL 25 DAY), '未服药测量'),
(2, 'blood_pressure', 132.00, 84.00,  DATE_SUB(NOW(), INTERVAL 30 DAY), '服药后'),
(2, 'blood_sugar', 7.50,  NULL, DATE_SUB(NOW(), INTERVAL 1 DAY),  '空腹血糖偏高'),
(2, 'blood_sugar', 6.30,  NULL, DATE_SUB(NOW(), INTERVAL 3 DAY),  '空腹血糖临界'),
(2, 'blood_sugar', 5.20,  NULL, DATE_SUB(NOW(), INTERVAL 5 DAY),  '正常'),
(2, 'blood_sugar', 12.00, NULL, DATE_SUB(NOW(), INTERVAL 8 DAY),  '高危'),
(2, 'blood_sugar', 8.50,  NULL, DATE_SUB(NOW(), INTERVAL 12 DAY), '偏高'),
(2, 'blood_sugar', 5.80,  NULL, DATE_SUB(NOW(), INTERVAL 15 DAY), '正常'),
(2, 'blood_sugar', 4.50,  NULL, DATE_SUB(NOW(), INTERVAL 20 DAY), '正常'),
(2, 'blood_sugar', 9.20,  NULL, DATE_SUB(NOW(), INTERVAL 28 DAY), '偏高');

-- ── 王秀英（member_id=3）血压 ──
INSERT INTO `health_record` (`member_id`, `record_type`, `value1`, `value2`, `record_time`, `note`) VALUES
(3, 'blood_pressure', 140.00, 90.00, DATE_SUB(NOW(), INTERVAL 2 DAY),  '中危'),
(3, 'blood_pressure', 130.00, 85.00, DATE_SUB(NOW(), INTERVAL 4 DAY),  '低危'),
(3, 'blood_pressure', 125.00, 80.00, DATE_SUB(NOW(), INTERVAL 6 DAY),  '正常'),
(3, 'blood_pressure', 155.00, 96.00, DATE_SUB(NOW(), INTERVAL 10 DAY), '偏高'),
(3, 'blood_pressure', 118.00, 76.00, DATE_SUB(NOW(), INTERVAL 15 DAY), '正常'),
(3, 'blood_pressure', 135.00, 86.00, DATE_SUB(NOW(), INTERVAL 22 DAY), '低危');

-- ── 张小美（member_id=4）体脂（儿童） ──
INSERT INTO `health_record` (`member_id`, `record_type`, `value1`, `value2`, `record_time`, `note`) VALUES
(4, 'body_fat', 28.00, 20.00, DATE_SUB(NOW(), INTERVAL 2 DAY),  '正常'),
(4, 'body_fat', 29.00, 21.50, DATE_SUB(NOW(), INTERVAL 6 DAY),  '正常'),
(4, 'body_fat', 27.50, 19.00, DATE_SUB(NOW(), INTERVAL 12 DAY), '正常');

-- ── 张三本人（member_id=5）体脂+血压 ──
INSERT INTO `health_record` (`member_id`, `record_type`, `value1`, `value2`, `record_time`, `note`) VALUES
(5, 'body_fat', 78.00, 22.00, DATE_SUB(NOW(), INTERVAL 1 DAY),  '正常'),
(5, 'body_fat', 79.00, 23.50, DATE_SUB(NOW(), INTERVAL 3 DAY),  '正常'),
(5, 'body_fat', 80.00, 26.00, DATE_SUB(NOW(), INTERVAL 7 DAY),  '体脂偏高'),
(5, 'body_fat', 77.00, 21.00, DATE_SUB(NOW(), INTERVAL 14 DAY), '正常'),
(5, 'body_fat', 81.00, 27.50, DATE_SUB(NOW(), INTERVAL 21 DAY), '偏高');

-- ── 李四本人（member_id=9）体脂+血压（高血脂） ──
INSERT INTO `health_record` (`member_id`, `record_type`, `value1`, `value2`, `record_time`, `note`) VALUES
(9, 'body_fat', 85.00, 29.00, DATE_SUB(NOW(), INTERVAL 1 DAY),  '体脂偏高'),
(9, 'body_fat', 84.00, 28.00, DATE_SUB(NOW(), INTERVAL 5 DAY),  '偏高'),
(9, 'body_fat', 86.00, 30.00, DATE_SUB(NOW(), INTERVAL 10 DAY), '偏高'),
(9, 'blood_pressure', 135.00, 88.00, DATE_SUB(NOW(), INTERVAL 3 DAY), '低危'),
(9, 'blood_pressure', 128.00, 82.00, DATE_SUB(NOW(), INTERVAL 8 DAY), '正常');

-- ── 王五本人（member_id=11）血压（年轻人） ──
INSERT INTO `health_record` (`member_id`, `record_type`, `value1`, `value2`, `record_time`, `note`) VALUES
(11, 'blood_pressure', 125.00, 80.00, DATE_SUB(NOW(), INTERVAL 2 DAY),  '正常'),
(11, 'blood_pressure', 118.00, 75.00, DATE_SUB(NOW(), INTERVAL 6 DAY),  '正常'),
(11, 'blood_pressure', 130.00, 85.00, DATE_SUB(NOW(), INTERVAL 12 DAY), '低危'),
(11, 'blood_pressure', 122.00, 78.00, DATE_SUB(NOW(), INTERVAL 18 DAY), '正常'),
(11, 'blood_pressure', 115.00, 72.00, DATE_SUB(NOW(), INTERVAL 25 DAY), '正常');

-- ── 赵六本人（member_id=12）体脂（女性） ──
INSERT INTO `health_record` (`member_id`, `record_type`, `value1`, `value2`, `record_time`, `note`) VALUES
(12, 'body_fat', 55.00, 28.00, DATE_SUB(NOW(), INTERVAL 2 DAY),  '正常'),
(12, 'body_fat', 56.00, 30.00, DATE_SUB(NOW(), INTERVAL 5 DAY),  '正常'),
(12, 'body_fat', 57.00, 35.00, DATE_SUB(NOW(), INTERVAL 9 DAY),  '体脂偏高'),
(12, 'body_fat', 54.00, 27.00, DATE_SUB(NOW(), INTERVAL 14 DAY), '正常'),
(12, 'body_fat', 56.50, 34.00, DATE_SUB(NOW(), INTERVAL 20 DAY), '偏高');

-- ── 孙七本人（member_id=14）血糖（糖尿病患者） ──
INSERT INTO `health_record` (`member_id`, `record_type`, `value1`, `value2`, `record_time`, `note`) VALUES
(14, 'blood_sugar', 10.50, NULL, DATE_SUB(NOW(), INTERVAL 1 DAY),  '空腹高'),
(14, 'blood_sugar', 8.20,  NULL, DATE_SUB(NOW(), INTERVAL 2 DAY),  '中危'),
(14, 'blood_sugar', 6.80,  NULL, DATE_SUB(NOW(), INTERVAL 4 DAY),  '偏高'),
(14, 'blood_sugar', 13.50, NULL, DATE_SUB(NOW(), INTERVAL 6 DAY),  '高危'),
(14, 'blood_sugar', 7.20,  NULL, DATE_SUB(NOW(), INTERVAL 8 DAY),  '中危'),
(14, 'blood_sugar', 5.60,  NULL, DATE_SUB(NOW(), INTERVAL 11 DAY), '正常'),
(14, 'blood_sugar', 6.50,  NULL, DATE_SUB(NOW(), INTERVAL 15 DAY), '低危'),
(14, 'blood_sugar', 11.00, NULL, DATE_SUB(NOW(), INTERVAL 20 DAY), '高危'),
(14, 'blood_sugar', 5.00,  NULL, DATE_SUB(NOW(), INTERVAL 25 DAY), '正常'),
(14, 'blood_sugar', 14.00, NULL, DATE_SUB(NOW(), INTERVAL 30 DAY), '高危');

-- ── 孙爷爷（member_id=15）血压（多慢病老人） ──
INSERT INTO `health_record` (`member_id`, `record_type`, `value1`, `value2`, `record_time`, `note`) VALUES
(15, 'blood_pressure', 165.00, 100.00, DATE_SUB(NOW(), INTERVAL 1 DAY),  '高危'),
(15, 'blood_pressure', 150.00, 95.00,  DATE_SUB(NOW(), INTERVAL 3 DAY),  '中危'),
(15, 'blood_pressure', 185.00, 110.00, DATE_SUB(NOW(), INTERVAL 5 DAY),  '极高危'),
(15, 'blood_pressure', 140.00, 90.00,  DATE_SUB(NOW(), INTERVAL 7 DAY),  '中危'),
(15, 'blood_pressure', 130.00, 85.00,  DATE_SUB(NOW(), INTERVAL 10 DAY), '低危'),
(15, 'blood_pressure', 120.00, 78.00,  DATE_SUB(NOW(), INTERVAL 14 DAY), '正常'),
(15, 'blood_pressure', 170.00, 105.00, DATE_SUB(NOW(), INTERVAL 18 DAY), '高危'),
(15, 'blood_pressure', 128.00, 82.00,  DATE_SUB(NOW(), INTERVAL 22 DAY), '正常'),
(15, 'blood_pressure', 155.00, 98.00,  DATE_SUB(NOW(), INTERVAL 28 DAY), '中危');

-- ============================================================
-- 4. 预警记录（与异常健康记录对应）
-- ============================================================
-- record_id 是自增的，按插入顺序: 测试本人8条, 张建国18条, 王秀英6条, 张小美3条, 张三本人5条, 李四本人5条, 王五本人5条, 赵六本人5条, 孙七本人10条, 孙爷爷9条
-- 累计偏移:
--   测试本人  : record_id 1-8
--   张建国    : record_id 9-26
--   王秀英    : record_id 27-32
--   张小美    : record_id 33-35
--   张三本人  : record_id 36-40
--   李四本人  : record_id 41-45
--   王五本人  : record_id 46-50
--   赵六本人  : record_id 51-55
--   孙七本人  : record_id 56-65
--   孙爷爷    : record_id 66-74

-- 测试本人 体脂偏高预警（member_id=1, record_id=7, 体脂26%>25%男性标准）
INSERT INTO `alert_record` (`member_id`, `record_id`, `alert_type`, `alert_level`, `alert_message`, `is_read`, `created_at`) VALUES
(1,  7,  'high', 'medium', '测试本人体脂率偏高（中危）：体脂率26.0%，男性标准25%', 0, DATE_SUB(NOW(), INTERVAL 7 DAY));

-- 张建国 血压预警（member_id=2）
INSERT INTO `alert_record` (`member_id`, `record_id`, `alert_type`, `alert_level`, `alert_message`, `is_read`, `created_at`) VALUES
(2,  11, 'high', 'high',   '张建国血压偏高（高危）：收缩压182mmHg，舒张压105mmHg',  0, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(2,  13, 'high', 'medium', '张建国血压偏高（中危）：收缩压150mmHg，舒张压95mmHg',   0, DATE_SUB(NOW(), INTERVAL 7 DAY)),
(2,  16, 'high', 'medium', '张建国血压偏高（中危）：收缩压160mmHg，舒张压100mmHg',  1, DATE_SUB(NOW(), INTERVAL 20 DAY)),
(2,  17, 'high', 'high',   '张建国血压偏高（高危）：收缩压175mmHg，舒张压108mmHg',  1, DATE_SUB(NOW(), INTERVAL 25 DAY));

-- 张建国 血糖预警
INSERT INTO `alert_record` (`member_id`, `record_id`, `alert_type`, `alert_level`, `alert_message`, `is_read`, `created_at`) VALUES
(2,  19, 'high', 'medium', '张建国血糖偏高（中危）：空腹血糖7.5mmol/L',              0, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(2,  22, 'high', 'high',   '张建国血糖偏高（高危）：空腹血糖12.0mmol/L',             1, DATE_SUB(NOW(), INTERVAL 8 DAY)),
(2,  23, 'high', 'medium', '张建国血糖偏高（中危）：空腹血糖8.5mmol/L',              0, DATE_SUB(NOW(), INTERVAL 12 DAY)),
(2,  26, 'high', 'medium', '张建国血糖偏高（中危）：空腹血糖9.2mmol/L',              1, DATE_SUB(NOW(), INTERVAL 28 DAY));

-- 王秀英 血压预警（member_id=3）
INSERT INTO `alert_record` (`member_id`, `record_id`, `alert_type`, `alert_level`, `alert_message`, `is_read`, `created_at`) VALUES
(3,  27, 'high', 'medium', '王秀英血压偏高（中危）：收缩压140mmHg，舒张压90mmHg',   0, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(3,  28, 'high', 'low',    '王秀英血压偏高（低危）：收缩压130mmHg，舒张压85mmHg',   0, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(3,  30, 'high', 'medium', '王秀英血压偏高（中危）：收缩压155mmHg，舒张压96mmHg',   1, DATE_SUB(NOW(), INTERVAL 10 DAY)),
(3,  32, 'high', 'low',    '王秀英血压偏高（低危）：收缩压135mmHg，舒张压86mmHg',   1, DATE_SUB(NOW(), INTERVAL 22 DAY));

-- 张三本人 体脂预警（member_id=5, 男性体脂>25%）
INSERT INTO `alert_record` (`member_id`, `record_id`, `alert_type`, `alert_level`, `alert_message`, `is_read`, `created_at`) VALUES
(5,  38, 'high', 'medium', '张三本人体脂率偏高（中危）：体脂率26.0%，男性标准25%',   0, DATE_SUB(NOW(), INTERVAL 7 DAY)),
(5,  40, 'high', 'medium', '张三本人体脂率偏高（中危）：体脂率27.5%，男性标准25%',   0, DATE_SUB(NOW(), INTERVAL 21 DAY));

-- 李四本人 体脂+血压预警（member_id=9）
INSERT INTO `alert_record` (`member_id`, `record_id`, `alert_type`, `alert_level`, `alert_message`, `is_read`, `created_at`) VALUES
(9,  41, 'high', 'medium', '李四本人体脂率偏高（中危）：体脂率29.0%，男性标准25%',   1, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(9,  42, 'high', 'medium', '李四本人体脂率偏高（中危）：体脂率28.0%，男性标准25%',   1, DATE_SUB(NOW(), INTERVAL 5 DAY)),
(9,  43, 'high', 'medium', '李四本人体脂率偏高（中危）：体脂率30.0%，男性标准25%',   1, DATE_SUB(NOW(), INTERVAL 10 DAY)),
(9,  44, 'high', 'low',    '李四本人血压偏高（低危）：收缩压135mmHg，舒张压88mmHg',  0, DATE_SUB(NOW(), INTERVAL 3 DAY));

-- 王五本人 低危血压预警（member_id=11）
INSERT INTO `alert_record` (`member_id`, `record_id`, `alert_type`, `alert_level`, `alert_message`, `is_read`, `created_at`) VALUES
(11, 48, 'high', 'low',    '王五本人血压偏高（低危）：收缩压130mmHg，舒张压85mmHg',  0, DATE_SUB(NOW(), INTERVAL 12 DAY));

-- 赵六本人 体脂预警（member_id=12, 女性体脂>33%）
INSERT INTO `alert_record` (`member_id`, `record_id`, `alert_type`, `alert_level`, `alert_message`, `is_read`, `created_at`) VALUES
(12, 53, 'high', 'medium', '赵六本人体脂率偏高（中危）：体脂率35.0%，女性标准33%',   0, DATE_SUB(NOW(), INTERVAL 9 DAY)),
(12, 55, 'high', 'medium', '赵六本人体脂率偏高（中危）：体脂率34.0%，女性标准33%',   0, DATE_SUB(NOW(), INTERVAL 20 DAY));

-- 孙七本人 血糖预警（member_id=14）
INSERT INTO `alert_record` (`member_id`, `record_id`, `alert_type`, `alert_level`, `alert_message`, `is_read`, `created_at`) VALUES
(14, 56, 'high', 'medium', '孙七本人血糖偏高（中危）：空腹血糖10.5mmol/L',            0, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(14, 57, 'high', 'medium', '孙七本人血糖偏高（中危）：空腹血糖8.2mmol/L',             0, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(14, 58, 'high', 'low',    '孙七本人血糖偏高（低危）：空腹血糖6.8mmol/L',             0, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(14, 59, 'high', 'high',   '孙七本人血糖偏高（高危）：空腹血糖13.5mmol/L',            1, DATE_SUB(NOW(), INTERVAL 6 DAY)),
(14, 60, 'high', 'medium', '孙七本人血糖偏高（中危）：空腹血糖7.2mmol/L',             0, DATE_SUB(NOW(), INTERVAL 8 DAY)),
(14, 62, 'high', 'low',    '孙七本人血糖偏高（低危）：空腹血糖6.5mmol/L',             1, DATE_SUB(NOW(), INTERVAL 15 DAY)),
(14, 63, 'high', 'high',   '孙七本人血糖偏高（高危）：空腹血糖11.0mmol/L',            0, DATE_SUB(NOW(), INTERVAL 20 DAY)),
(14, 65, 'high', 'high',   '孙七本人血糖偏高（高危）：空腹血糖14.0mmol/L',            1, DATE_SUB(NOW(), INTERVAL 30 DAY));

-- 孙爷爷 血压预警（member_id=15）
INSERT INTO `alert_record` (`member_id`, `record_id`, `alert_type`, `alert_level`, `alert_message`, `is_read`, `created_at`) VALUES
(15, 66, 'high', 'high',   '孙爷爷血压偏高（高危）：收缩压165mmHg，舒张压100mmHg',   0, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(15, 67, 'high', 'medium', '孙爷爷血压偏高（中危）：收缩压150mmHg，舒张压95mmHg',    0, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(15, 68, 'high', 'high',   '孙爷爷血压偏高（高危）：收缩压185mmHg，舒张压110mmHg',   0, DATE_SUB(NOW(), INTERVAL 5 DAY)),
(15, 69, 'high', 'medium', '孙爷爷血压偏高（中危）：收缩压140mmHg，舒张压90mmHg',    1, DATE_SUB(NOW(), INTERVAL 7 DAY)),
(15, 70, 'high', 'low',    '孙爷爷血压偏高（低危）：收缩压130mmHg，舒张压85mmHg',    1, DATE_SUB(NOW(), INTERVAL 10 DAY)),
(15, 72, 'high', 'high',   '孙爷爷血压偏高（高危）：收缩压170mmHg，舒张压105mmHg',   1, DATE_SUB(NOW(), INTERVAL 18 DAY)),
(15, 74, 'high', 'medium', '孙爷爷血压偏高（中危）：收缩压155mmHg，舒张压98mmHg',    1, DATE_SUB(NOW(), INTERVAL 28 DAY));

-- ============================================================
-- 5. 共享权限
-- ============================================================
INSERT INTO `share_permission` (`owner_user_id`, `target_user_id`, `member_id`, `permission_type`) VALUES
(1, 2, 2, 'read'),
(1, 2, 3, 'read'),
(1, 3, 2, 'edit'),
(2, 1, 6, 'read'),
(6, 5, 14, 'read');

-- ============================================================
-- 汇总
-- ============================================================
SELECT '✅ 测试数据重置完毕!' AS result;
SELECT CONCAT('用户: ',       (SELECT COUNT(*) FROM `user`),           ' 个') AS info;
SELECT CONCAT('家庭成员: ',   (SELECT COUNT(*) FROM `family_member`), ' 个') AS info;
SELECT CONCAT('健康记录: ',   (SELECT COUNT(*) FROM `health_record`), ' 条') AS info;
SELECT CONCAT('预警记录: ',   (SELECT COUNT(*) FROM `alert_record`),  ' 条') AS info;
SELECT CONCAT('共享权限: ',   (SELECT COUNT(*) FROM `share_permission`), ' 条') AS info;
