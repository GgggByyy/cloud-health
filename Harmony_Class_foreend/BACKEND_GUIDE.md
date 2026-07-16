# 家庭健康管家元服务 — 后端开发规范与接口文档

> **版本**：V1.0 | **日期**：2025-07-13 | **组长**：关博元（23009200729）

---

## 一、阶段5必要性分析

### 1.1 元服务卡片（原子化服务）

**必要性：中等**

元服务卡片是鸿蒙生态的核心差异化特性——用户无需打开 APP，即可在桌面直接看到今日血压/血糖数据和预警信息。这在项目评审中是**重要加分项**，体现对鸿蒙原子化服务理念的理解。

**实现难度**：需要配置 `FormExtensionAbility` + `form_config.json` + 卡片 UI 布局，约 2-3 小时。可降级为仅展示静态数据卡片。

**建议**：如果答辩时间充足，做一个简单的 2×2 健康数据卡片展示；时间紧张则跳过。

### 1.2 分布式数据同步

**必要性：低**

分布式同步需要同一华为账号的多台设备，且需要 HarmonyOS 真机环境才能验证。在当前纯模拟器开发场景下**无法调试**。

**建议**：在 PPT 中作为"后续规划"提及即可，不做代码实现。

### 1.3 结论

| 特性 | 必要性 | 建议 |
|------|--------|------|
| 元服务卡片 | ⭐⭐⭐ 加分项 | 有时间的做一个简单卡片 |
| 分布式同步 | ⭐ 无法验证 | PPT 中作为展望 |
| 全量联调测试 | ⭐⭐⭐⭐ 必须 | 前后端联调 + 27条用例测试 |

**当前阶段 1-4 已完成前端全部核心功能开发，可以直接进入前后端联调和测试阶段。**

---

## 二、前端完成度评估

### 已完成的 8 个页面

| 页面 | 功能 | 状态 |
|------|------|------|
| `Index.ets` | Token 检查 → 自动跳转 | ✅ |
| `LoginPage.ets` | 登录 / 注册双模式 + 表单校验 + Token 存储 | ✅ |
| `HomePage.ets` | 底部 Tab 导航 + 仪表盘 + 预警角标 + 成员切换 | ✅ |
| `RecordPage.ets` | 血压/血糖/体脂三种表单 + 前端校验 + 保存 | ✅ |
| `AlertListPage.ets` | 预警列表 + 筛选 + 标记已读 | ✅ |
| `DataDetailPage.ets` | 历史记录列表 + 周期切换 + 趋势图占位 | ✅ |
| `ProfilePage.ets` | 个人中心 + 预警入口 + 共享入口 + 退出 | ✅ |
| `SharePage.ets` | 共享管理（我共享的 / 共享给我的）+ 取消共享 | ✅ |

### 已完成的 5 个服务层

| 服务 | 方法 |
|------|------|
| `UserService` | register / login / getInfo / updateProfile / changePassword |
| `MemberService` | getList / add / update / delete |
| `RecordService` | add / getList / update / delete / getStats |
| `AlertService` | getList / markRead / getUnreadCount |
| `ShareService` | share / getMyShared / getSharedToMe / cancel |

**前端已具备完整的 API 调用能力，只需后端接口可用即可联调。**

---

## 三、后端技术规范

### 3.1 技术栈

| 组件 | 版本 | 说明 |
|------|------|------|
| JDK | 17 | LTS 版本 |
| SpringBoot | 3.x | 主框架 |
| SpringMVC | 内嵌 | RESTful API |
| MyBatis-Plus | 3.5+ | ORM，简化 CRUD |
| MySQL | 8.x | InnoDB 引擎，utf8mb4 编码 |
| jjwt | 0.12+ | JWT Token 生成和验证 |
| BCrypt | Spring Security 内嵌 | 密码加密 |
| Lombok | 1.18+ | 减少样板代码 |
| Jakarta Validation | 内嵌 | 参数校验 |

### 3.2 项目结构

```
backend/
├── pom.xml
├── src/main/java/com/healthfamily/
│   ├── HealthFamilyApplication.java          # 启动类
│   ├── config/
│   │   ├── WebConfig.java                    # 跨域配置
│   │   ├── JwtConfig.java                    # JWT 工具类
│   │   └── MyBatisPlusConfig.java            # 分页插件
│   ├── controller/
│   │   ├── UserController.java               # 用户接口
│   │   ├── MemberController.java             # 成员接口
│   │   ├── RecordController.java             # 健康记录接口
│   │   ├── AlertController.java              # 预警接口
│   │   └── ShareController.java              # 共享接口
│   ├── service/
│   │   ├── UserService.java                  # 用户业务逻辑
│   │   ├── MemberService.java                # 成员业务逻辑
│   │   ├── RecordService.java                # 记录+预警业务逻辑
│   │   └── ShareService.java                 # 共享业务逻辑
│   ├── mapper/
│   │   ├── UserMapper.java                   # 用户 Mapper
│   │   ├── MemberMapper.java                 # 成员 Mapper
│   │   ├── RecordMapper.java                 # 记录 Mapper
│   │   ├── AlertMapper.java                  # 预警 Mapper
│   │   └── ShareMapper.java                  # 共享 Mapper
│   ├── entity/
│   │   ├── User.java
│   │   ├── FamilyMember.java
│   │   ├── HealthRecord.java
│   │   ├── AlertRecord.java
│   │   └── SharePermission.java
│   ├── dto/
│   │   ├── LoginRequest.java                 # 登录请求体
│   │   ├── RegisterRequest.java              # 注册请求体
│   │   ├── ChangePasswordRequest.java        # 修改密码请求体
│   │   ├── ShareRequest.java                 # 共享请求体
│   │   └── ApiResponse.java                  # 统一响应体
│   ├── common/
│   │   ├── JwtInterceptor.java               # JWT 拦截器
│   │   └── AlertRuleEngine.java              # 预警规则引擎
│   └── exception/
│       └── GlobalExceptionHandler.java        # 全局异常处理
└── src/main/resources/
    ├── application.yml                        # 应用配置
    └── sql/
        └── init.sql                           # 建库建表 SQL
```

### 3.3 统一响应格式

所有接口返回以下 JSON 结构：

```json
{
  "code": 200,
  "message": "success",
  "data": {}
}
```

- `code: 200` — 成功
- `code: 400` — 参数错误
- `code: 401` — 未登录 / Token 过期
- `code: 403` — 无权访问
- `code: 500` — 服务器错误

### 3.4 认证规范

- 登录成功后返回 JWT Token，格式：`{ "code": 200, "data": { "token": "xxx", "user": {...} } }`
- 后续请求在 Header 中携带：`Authorization: Bearer <token>`
- Token 有效期 7 天
- JWT 拦截器放行路径：`/api/v1/user/register`、`/api/v1/user/login`
- 其余接口均需 Token 验证

### 3.5 数据库配置

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/health_family?useUnicode=true&characterEncoding=utf8mb4&serverTimezone=Asia/Shanghai
    username: root
    password: your_password
    driver-class-name: com.mysql.cj.jdbc.Driver
  server:
    port: 8080
```

---

## 四、完整接口清单（19个）

### 4.1 用户模块 `/api/v1/user`

| 方法 | 路径 | 说明 | 是否需要 Token | 请求体 |
|------|------|------|:---:|------|
| POST | `/register` | 用户注册 | ❌ | `{ username, password, phone }` |
| POST | `/login` | 用户登录 | ❌ | `{ username, password }` |
| GET | `/info` | 获取当前用户信息 | ✅ | — |
| PUT | `/profile` | 修改个人信息 | ✅ | `{ nickname, gender, age, height }` |
| PUT | `/password` | 修改密码 | ✅ | `{ oldPassword, newPassword }` |

**登录返回示例**：
```json
{
  "code": 200,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIs...",
    "user": {
      "userId": 1,
      "username": "zhangsan",
      "nickname": "张三",
      "phone": "13800138000",
      "gender": 1,
      "age": 35,
      "height": 170.0
    }
  }
}
```

### 4.2 家庭成员模块 `/api/v1/member`

| 方法 | 路径 | 说明 | 是否需要 Token |
|------|------|------|:---:|
| POST | (空) | 添加家庭成员 | ✅ |
| GET | `/list` | 获取当前用户的成员列表 | ✅ |
| PUT | `/{id}` | 编辑成员信息 | ✅ |
| DELETE | `/{id}` | 删除成员 | ✅ |

**添加成员请求体**：
```json
{
  "name": "父亲",
  "gender": 1,
  "age": 65,
  "relation": "父亲",
  "chronicDisease": "高血压"
}
```

### 4.3 健康记录模块 `/api/v1/record`

| 方法 | 路径 | 说明 | 是否需要 Token |
|------|------|------|:---:|
| POST | (空) | 录入健康数据 | ✅ |
| GET | `/list` | 分页查询记录 | ✅ |
| PUT | `/{id}` | 修改记录 | ✅ |
| DELETE | `/{id}` | 删除记录 | ✅ |
| GET | `/stats` | 获取统计数据 | ✅ |

**录入请求体**：
```json
{
  "memberId": 1,
  "recordType": "blood_pressure",
  "value1": 120,
  "value2": 80,
  "recordTime": "2025-07-13 08:30:00",
  "note": "晨起测量"
}
```

**查询参数**：`?memberId=1&recordType=blood_pressure&startDate=2025-07-01&endDate=2025-07-13&page=1&size=20`

**统计参数**：`?memberId=1&recordType=blood_pressure&period=week`

**统计返回**：
```json
{
  "code": 200,
  "data": {
    "avg": 118.5,
    "max": 135,
    "min": 105,
    "count": 7
  }
}
```

### 4.4 预警模块 `/api/v1/alert`

| 方法 | 路径 | 说明 | 是否需要 Token |
|------|------|------|:---:|
| GET | `/list` | 获取预警列表（分页+筛选） | ✅ |
| PUT | `/{id}/read` | 标记已读 | ✅ |
| GET | `/unread-count` | 获取未读预警数 | ✅ |

**查询参数**：`?memberId=1&isRead=0&page=1&size=20`

**⚠️ 预警自动生成**：在 `RecordService.add()` 中，保存健康数据后立即调用 `AlertRuleEngine.evaluate(record)`，根据阈值判断是否生成预警记录。

### 4.5 共享模块 `/api/v1/share`

| 方法 | 路径 | 说明 | 是否需要 Token |
|------|------|------|:---:|
| POST | (空) | 创建共享授权 | ✅ |
| GET | `/my-shared` | 查看我共享给他人的 | ✅ |
| GET | `/shared-to-me` | 查看他人共享给我的 | ✅ |
| DELETE | `/{id}` | 取消共享 | ✅ |

**创建共享请求体**：
```json
{
  "targetUsername": "lisi",
  "memberId": 1,
  "permissionType": "read"
}
```

**共享列表返回项**：
```json
{
  "shareId": 1,
  "ownerUsername": "zhangsan",
  "targetUsername": "lisi",
  "memberId": 1,
  "memberName": "父亲",
  "permissionType": "read"
}
```

---

## 五、数据库建表 SQL

在 `src/main/resources/sql/init.sql` 中执行：

```sql
CREATE DATABASE IF NOT EXISTS health_family DEFAULT CHARSET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE health_family;

-- 用户表
CREATE TABLE user (
    user_id    BIGINT AUTO_INCREMENT PRIMARY KEY,
    username   VARCHAR(50)  NOT NULL UNIQUE,
    password   VARCHAR(255) NOT NULL COMMENT 'BCrypt加密',
    phone      VARCHAR(20),
    nickname   VARCHAR(50),
    gender     TINYINT DEFAULT 0 COMMENT '0未知1男2女',
    age        INT,
    height     DECIMAL(5,1) COMMENT '身高cm',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 家庭成员表
CREATE TABLE family_member (
    member_id       BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id         BIGINT NOT NULL,
    name            VARCHAR(50) NOT NULL,
    gender          TINYINT DEFAULT 0,
    age             INT,
    relation        VARCHAR(20) COMMENT '关系',
    chronic_disease VARCHAR(200),
    FOREIGN KEY (user_id) REFERENCES user(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 健康记录表
CREATE TABLE health_record (
    record_id   BIGINT AUTO_INCREMENT PRIMARY KEY,
    member_id   BIGINT NOT NULL,
    record_type VARCHAR(20) NOT NULL COMMENT 'blood_pressure/blood_sugar/body_fat',
    value1      DECIMAL(8,2) NOT NULL COMMENT '收缩压/空腹血糖/体重kg',
    value2      DECIMAL(8,2) COMMENT '舒张压/餐后血糖/体脂率%',
    record_time DATETIME NOT NULL,
    note        VARCHAR(500),
    FOREIGN KEY (member_id) REFERENCES family_member(member_id) ON DELETE CASCADE,
    INDEX idx_member_type_time (member_id, record_type, record_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 预警记录表
CREATE TABLE alert_record (
    alert_id      BIGINT AUTO_INCREMENT PRIMARY KEY,
    member_id     BIGINT NOT NULL,
    record_id     BIGINT,
    alert_type    VARCHAR(30) NOT NULL COMMENT 'high/low/abnormal',
    alert_level   VARCHAR(10) NOT NULL COMMENT 'low/medium/high',
    alert_message VARCHAR(500) NOT NULL,
    is_read       TINYINT DEFAULT 0,
    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES family_member(member_id) ON DELETE CASCADE,
    FOREIGN KEY (record_id) REFERENCES health_record(record_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 共享权限表
CREATE TABLE share_permission (
    share_id        BIGINT AUTO_INCREMENT PRIMARY KEY,
    owner_user_id   BIGINT NOT NULL COMMENT '数据所有者',
    target_user_id  BIGINT NOT NULL COMMENT '被授权用户',
    member_id       BIGINT NOT NULL,
    permission_type VARCHAR(10) NOT NULL COMMENT 'read/edit',
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (owner_user_id)  REFERENCES user(user_id) ON DELETE CASCADE,
    FOREIGN KEY (target_user_id) REFERENCES user(user_id) ON DELETE CASCADE,
    FOREIGN KEY (member_id)      REFERENCES family_member(member_id) ON DELETE CASCADE,
    UNIQUE KEY uk_share (owner_user_id, target_user_id, member_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

---

## 六、预警规则引擎实现

`AlertRuleEngine.java` 核心逻辑：

```java
public class AlertRuleEngine {

    public static AlertRecord evaluate(HealthRecord record, FamilyMember member) {
        AlertRecord alert = null;

        switch (record.getRecordType()) {
            case "blood_pressure":
                alert = evaluateBloodPressure(record, member);
                break;
            case "blood_sugar":
                alert = evaluateBloodSugar(record, member);
                break;
            case "body_fat":
                alert = evaluateBodyFat(record, member);
                break;
        }
        return alert; // null 表示正常
    }

    private static AlertRecord evaluateBloodPressure(HealthRecord r, FamilyMember m) {
        double systolic = r.getValue1();
        double diastolic = r.getValue2();

        if (systolic >= 180 || diastolic >= 110) {
            return buildAlert(m, r, "high", "high",
                "血压危险: 收缩压" + systolic + "/舒张压" + diastolic + " mmHg，请立即就医");
        }
        if (systolic >= 140 || diastolic >= 90) {
            return buildAlert(m, r, "high", "medium",
                "血压偏高: " + systolic + "/" + diastolic + " mmHg，建议监测并咨询医生");
        }
        if (systolic >= 130 || diastolic >= 85) {
            return buildAlert(m, r, "high", "low",
                "血压偏高倾向: " + systolic + "/" + diastolic + " mmHg，注意生活方式");
        }
        return null;
    }

    private static AlertRecord evaluateBloodSugar(HealthRecord r, FamilyMember m) {
        double value = r.getValue1();
        if (value >= 11.1) {
            return buildAlert(m, r, "high", "high", "血糖危险: " + value + " mmol/L");
        }
        if (value >= 7.0) {
            return buildAlert(m, r, "high", "medium", "血糖偏高: " + value + " mmol/L");
        }
        if (value >= 6.1) {
            return buildAlert(m, r, "high", "low", "血糖偏高倾向: " + value + " mmol/L");
        }
        return null;
    }

    private static AlertRecord evaluateBodyFat(HealthRecord r, FamilyMember m) {
        double fatRate = r.getValue2();
        // 简化：男性 >25% 预警，女性 >33% 预警
        boolean isMale = m.getGender() == 1;
        double threshold = isMale ? 25 : 33;
        if (fatRate > threshold) {
            return buildAlert(m, r, "high", "medium",
                "体脂率偏高: " + fatRate + "%，建议增加运动");
        }
        return null;
    }

    private static AlertRecord buildAlert(FamilyMember m, HealthRecord r,
            String type, String level, String msg) {
        AlertRecord alert = new AlertRecord();
        alert.setMemberId(m.getMemberId());
        alert.setRecordId(r.getRecordId());
        alert.setAlertType(type);
        alert.setAlertLevel(level);
        alert.setAlertMessage(msg);
        alert.setIsRead(0);
        return alert;
    }
}
```

---

## 七、前端对接配置

前端对接只需修改 `Constants.ets` 中的后端地址：

```typescript
// 真机调试（手机和电脑连同一 WiFi）
export const BASE_URL: string = 'http://192.168.x.x:8080'

// 模拟器调试
export const BASE_URL: string = 'http://10.0.2.2:8080'
```

---

## 八、开发建议与时间估算

| 任务 | 预计时长 | 负责人 |
|------|----------|--------|
| 建数据库 + 执行 SQL | 0.5h | 关博元 |
| SpringBoot 项目初始化 + 配置 | 1h | 关博元 |
| Entity + Mapper + MyBatis-Plus | 1h | 关博元 |
| 用户模块（5个接口） | 2h | 关博元 |
| 成员模块（4个接口） | 1.5h | 关博元 |
| 健康记录模块（5个接口+预警引擎） | 2.5h | 关博元 |
| 预警模块（3个接口） | 1h | 关博元 |
| 共享模块（4个接口） | 2h | 关博元 |
| JWT 拦截器 + 跨域配置 | 1h | 关博元 |
| 前后端联调 | 3h | 全体 |
| 测试 + Bug修复 | 2h | 王建宇 |
| **合计** | **~17.5h** | |

---

> **下一步**：后端开发完成后，启动 SpringBoot 服务，前端修改 `Constants.ets` 中 BASE_URL 指向后端地址，即可进入全量联调。
