# Implementation Plan: 家庭健康管家后端服务

**Input**: Feature specification from `spec/health-family-backend/spec.md`

## Summary

根据 BACKEND_GUIDE.md 文档，创建完整的 SpringBoot 3.x 后端项目，实现 19 个 REST API 接口。项目包含用户认证（JWT）、家庭成员 CRUD、健康数据录入/查询/统计、自动预警引擎、数据共享授权五大模块，配套数据库建表脚本和全局异常处理。

## Technical Context

**Language/Version**: Java 17 (LTS)  
**Primary Dependencies**: SpringBoot 3.x, SpringMVC, MyBatis-Plus 3.5+, jjwt 0.12+, Spring Security BCrypt, Lombok 1.18+, Jakarta Validation  
**Storage**: MySQL 8.x (InnoDB, utf8mb4)  
**Testing**: Maven Surefire + SpringBoot Test  
**Target Platform**: Localhost (端口 8080)  
**Project Type**: web-service (REST API)  
**Performance Goals**: 单机开发环境，支持前后端联调即可  
**Constraints**: JWT Token 有效期 7 天，统一响应格式 {code, message, data}  
**Scale/Scope**: 5个Controller、5个Service、5个Mapper、5个Entity、3个DTO、1个预警引擎

## Project Structure

### Documentation (this feature)

```text
spec/health-family-backend/
├── spec.md              # 需求规格
├── plan.md              # 本文件
└── tasks.md             # 任务分解
```

### Source Code (repository root)

```text
backend/
├── pom.xml
├── src/main/java/com/healthfamily/
│   ├── HealthFamilyApplication.java          # 启动类
│   ├── config/
│   │   ├── WebConfig.java                    # 跨域配置
│   │   ├── JwtConfig.java                    # JWT 工具类
│   │   └── MyBatisPlusConfig.java            # 分页插件
│   ├── controller/
│   │   ├── UserController.java               # 用户接口（5个）
│   │   ├── MemberController.java             # 成员接口（4个）
│   │   ├── RecordController.java             # 健康记录接口（5个）
│   │   ├── AlertController.java              # 预警接口（3个）
│   │   └── ShareController.java              # 共享接口（4个）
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

**Structure Decision**: 采用标准 SpringBoot 分层架构（Controller → Service → Mapper → Entity），独立 config/common/exception/dto 包，与文档中规划的项目结构完全一致。

## Complexity Tracking

无 Constitution Check 违规，不需要填写。

## Research & Decisions

### Decision 1: JWT 实现方案
- **Decision**: 使用 jjwt 0.12+ 库，在 JwtConfig 中封装 Token 生成/验证方法，通过 HandlerInterceptor 拦截请求验证 Token
- **Rationale**: 文档明确指定 jjwt，且 HandlerInterceptor 方式更灵活，可精确控制放行路径
- **Alternatives considered**: Spring Security 全套（过重，本项目只需简单 JWT 验证）

### Decision 2: 密码加密方案
- **Decision**: 使用 Spring Security 内嵌的 BCryptPasswordEncoder
- **Rationale**: 文档指定 BCrypt，且 Spring Security 内嵌无需额外依赖，只需引入 spring-security-crypto 单模块
- **Alternatives considered**: 单独引入 jBCrypt 库（多一个依赖，无必要）

### Decision 3: 分页实现方案
- **Decision**: 使用 MyBatis-Plus 内置分页插件 + Page 对象
- **Rationale**: MyBatis-Plus 分页插件配置简单，自动处理分页 SQL，与文档要求一致
- **Alternatives considered**: PageHelper（额外依赖，与 MyBatis-Plus 风格不统一）

### Decision 4: 预警引擎调用方式
- **Decision**: 在 RecordService.add() 中保存记录后同步调用 AlertRuleEngine.evaluate()，若返回非 null 则保存 AlertRecord
- **Rationale**: 预警必须实时生成，同步调用简单可靠，且数据量小不影响性能
- **Alternatives considered**: 异步事件驱动（增加复杂度，当前规模无必要）

### Decision 5: CORS 跨域配置
- **Decision**: 在 WebConfig 中使用 WebMvcConfigurer 重写 addCorsMappings，允许所有来源
- **Rationale**: 开发阶段需支持鸿蒙模拟器和真机访问，生产环境应限制具体域名
- **Alternatives considered**: @CrossOrigin 注解逐个配置（冗余，统一配置更简洁）

### Decision 6: 统一响应封装方式
- **Decision**: 定义 ApiResponse<T> 泛型类，提供 static 成功/失败工厂方法；Controller 统一返回 ApiResponse
- **Rationale**: 泛型保证类型安全，工厂方法简化调用，与文档的 {code, message, data} 结构完全匹配
- **Alternatives considered**: ResponseBodyAdvice 自动包装（灵活但调试不便，显式返回更清晰）

## Data Model

### User（用户表 user）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| userId | BIGINT | PK, AUTO_INCREMENT | 用户ID |
| username | VARCHAR(50) | NOT NULL, UNIQUE | 用户名 |
| password | VARCHAR(255) | NOT NULL | BCrypt加密密码 |
| phone | VARCHAR(20) | NULL | 手机号 |
| nickname | VARCHAR(50) | NULL | 昵称 |
| gender | TINYINT | DEFAULT 0 | 0未知/1男/2女 |
| age | INT | NULL | 年龄 |
| height | DECIMAL(5,1) | NULL | 身高cm |
| createdAt | DATETIME | DEFAULT CURRENT_TIMESTAMP | 创建时间 |

### FamilyMember（家庭成员表 family_member）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| memberId | BIGINT | PK, AUTO_INCREMENT | 成员ID |
| userId | BIGINT | NOT NULL, FK→user(userId) ON DELETE CASCADE | 所属用户 |
| name | VARCHAR(50) | NOT NULL | 姓名 |
| gender | TINYINT | DEFAULT 0 | 性别 |
| age | INT | NULL | 年龄 |
| relation | VARCHAR(20) | NULL | 关系 |
| chronicDisease | VARCHAR(200) | NULL | 慢性病 |

### HealthRecord（健康记录表 health_record）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| recordId | BIGINT | PK, AUTO_INCREMENT | 记录ID |
| memberId | BIGINT | NOT NULL, FK→family_member(memberId) ON DELETE CASCADE | 所属成员 |
| recordType | VARCHAR(20) | NOT NULL | blood_pressure/blood_sugar/body_fat |
| value1 | DECIMAL(8,2) | NOT NULL | 收缩压/空腹血糖/体重kg |
| value2 | DECIMAL(8,2) | NULL | 舒张压/餐后血糖/体脂率% |
| recordTime | DATETIME | NOT NULL | 记录时间 |
| note | VARCHAR(500) | NULL | 备注 |
| INDEX | idx_member_type_time | (member_id, record_type, record_time) | 查询索引 |

### AlertRecord（预警记录表 alert_record）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| alertId | BIGINT | PK, AUTO_INCREMENT | 预警ID |
| memberId | BIGINT | NOT NULL, FK→family_member(memberId) ON DELETE CASCADE | 所属成员 |
| recordId | BIGINT | FK→health_record(recordId) ON DELETE SET NULL | 关联记录 |
| alertType | VARCHAR(30) | NOT NULL | high/low/abnormal |
| alertLevel | VARCHAR(10) | NOT NULL | low/medium/high |
| alertMessage | VARCHAR(500) | NOT NULL | 预警消息 |
| isRead | TINYINT | DEFAULT 0 | 0未读/1已读 |
| createdAt | DATETIME | DEFAULT CURRENT_TIMESTAMP | 创建时间 |

### SharePermission（共享权限表 share_permission）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| shareId | BIGINT | PK, AUTO_INCREMENT | 共享ID |
| ownerUserId | BIGINT | NOT NULL, FK→user(userId) ON DELETE CASCADE | 数据所有者 |
| targetUserId | BIGINT | NOT NULL, FK→user(userId) ON DELETE CASCADE | 被授权用户 |
| memberId | BIGINT | NOT NULL, FK→family_member(memberId) ON DELETE CASCADE | 共享成员 |
| permissionType | VARCHAR(10) | NOT NULL | read/edit |
| createdAt | DATETIME | DEFAULT CURRENT_TIMESTAMP | 创建时间 |
| UNIQUE | uk_share | (owner_user_id, target_user_id, member_id) | 防止重复共享 |

## Contracts & Interfaces

### API 端点一览

#### 用户模块 `/api/v1/user`

| 方法 | 路径 | 请求体 | 响应data | Token |
|------|------|--------|----------|:-----:|
| POST | /register | {username, password, phone} | {userId, username, ...} | ❌ |
| POST | /login | {username, password} | {token, user} | ❌ |
| GET | /info | — | User对象 | ✅ |
| PUT | /profile | {nickname, gender, age, height} | 更新后的User | ✅ |
| PUT | /password | {oldPassword, newPassword} | null | ✅ |

#### 家庭成员模块 `/api/v1/member`

| 方法 | 路径 | 请求体 | 响应data | Token |
|------|------|--------|----------|:-----:|
| POST | / | {name, gender, age, relation, chronicDisease} | FamilyMember对象 | ✅ |
| GET | /list | — (userId从Token解析) | List\<FamilyMember\> | ✅ |
| PUT | /{id} | {name, gender, age, relation, chronicDisease} | 更新后的FamilyMember | ✅ |
| DELETE | /{id} | — | null | ✅ |

#### 健康记录模块 `/api/v1/record`

| 方法 | 路径 | 请求体/参数 | 响应data | Token |
|------|------|------------|----------|:-----:|
| POST | / | {memberId, recordType, value1, value2, recordTime, note} | HealthRecord对象 | ✅ |
| GET | /list | ?memberId&recordType&startDate&endDate&page&size | Page\<HealthRecord\> | ✅ |
| PUT | /{id} | 同POST请求体 | 更新后的HealthRecord | ✅ |
| DELETE | /{id} | — | null | ✅ |
| GET | /stats | ?memberId&recordType&period | {avg, max, min, count} | ✅ |

#### 预警模块 `/api/v1/alert`

| 方法 | 路径 | 请求参数 | 响应data | Token |
|------|------|---------|----------|:-----:|
| GET | /list | ?memberId&isRead&page&size | Page\<AlertRecord\> | ✅ |
| PUT | /{id}/read | — | null | ✅ |
| GET | /unread-count | ?memberId(可选) | {count} | ✅ |

#### 共享模块 `/api/v1/share`

| 方法 | 路径 | 请求体/参数 | 响应data | Token |
|------|------|------------|----------|:-----:|
| POST | / | {targetUsername, memberId, permissionType} | SharePermission对象 | ✅ |
| GET | /my-shared | — | List\<SharePermission\>含memberName | ✅ |
| GET | /shared-to-me | — | List\<SharePermission\>含memberName | ✅ |
| DELETE | /{id} | — | null | ✅ |

### JWT Token 规范

- 生成：登录成功后由 JwtConfig.generateToken(userId) 生成
- 携带：请求头 `Authorization: Bearer <token>`
- 验证：JwtInterceptor 从 Header 提取 Token，调用 JwtConfig.validateToken() 验证
- 放行路径：`/api/v1/user/register`、`/api/v1/user/login`
- 有效期：7天
- 载荷：userId（Subject）

### 统一响应格式

所有接口返回 `ApiResponse<T>`：
- 成功：`ApiResponse.success(data)` → {code:200, message:"success", data:T}
- 失败：`ApiResponse.error(code, message)` → {code:xxx, message:"错误描述", data:null}
- 参数校验失败：`ApiResponse.error(400, "参数错误")`
- 未认证：`ApiResponse.error(401, "未登录或Token过期")`
- 无权限：`ApiResponse.error(403, "无权访问")`
- 服务器异常：`ApiResponse.error(500, "服务器内部错误")`
