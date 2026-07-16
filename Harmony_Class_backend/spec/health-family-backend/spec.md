# Feature Specification: 家庭健康管家后端服务

**Created**: 2026-07-07  
**Status**: Draft  
**Input**: 后端开发规范与接口文档 (BACKEND_GUIDE.md V1.0)

## Overview

家庭健康管家后端服务是一个基于 SpringBoot 3.x 的 RESTful API 后端，为鸿蒙家庭健康管家元服务提供数据支撑。核心功能包括：用户认证（JWT）、家庭成员管理、健康数据录入与查询（血压/血糖/体脂）、基于阈值的自动预警生成、以及数据共享授权。共 19 个 API 接口，5 个数据实体，配套预警规则引擎和全局异常处理。

## User Scenarios & Testing *(mandatory)*

### User Story 1 - 用户注册与登录 (Priority: P1)

用户通过鸿蒙客户端注册账号并登录系统，获取 JWT Token 用于后续所有接口访问。登录后可查看和修改个人信息。

**Why this priority**: 认证是所有后续操作的前提，没有 Token 其他接口无法访问，必须最先实现和测试。

**Independent Test**: 可通过注册→登录→获取用户信息的完整流程独立测试，验证 JWT Token 生成与验证机制。

**Acceptance Scenarios**:

1. **Given** 用户未注册，**When** 提交注册信息（username/password/phone），**Then** 系统创建用户并返回成功，密码以 BCrypt 加密存储
2. **Given** 用户已注册，**When** 使用正确用户名和密码登录，**Then** 返回 JWT Token 和用户信息
3. **Given** 用户已登录，**When** 携带有效 Token 访问 /api/v1/user/info，**Then** 返回当前用户详细信息
4. **Given** 用户已登录，**When** 提交旧密码和新密码修改密码，**Then** 密码更新成功，旧密码失效
5. **Given** 用户提交重复用户名注册，**When** 注册接口被调用，**Then** 返回 400 错误提示用户名已存在

---

### User Story 2 - 家庭成员管理 (Priority: P2)

用户登录后可添加、查看、编辑、删除家庭成员，每个成员包含姓名、性别、年龄、关系、慢性病信息。

**Why this priority**: 健康记录和预警都依赖于家庭成员，必须在记录模块之前实现。

**Independent Test**: 可通过添加成员→查询列表→编辑→删除的 CRUD 完整流程独立测试。

**Acceptance Scenarios**:

1. **Given** 用户已登录，**When** 添加家庭成员（name/gender/age/relation/chronicDisease），**Then** 成员创建成功并关联到当前用户
2. **Given** 用户已有成员，**When** 请求成员列表，**Then** 返回当前用户下所有成员
3. **Given** 用户已登录，**When** 编辑某成员信息，**Then** 更新成功
4. **Given** 用户已登录，**When** 删除某成员，**Then** 该成员及其关联的健康记录和预警记录级联删除

---

### User Story 3 - 健康数据录入与查询 (Priority: P2)

用户为家庭成员录入血压/血糖/体脂数据，支持分页查询和统计（周/月/年周期）。

**Why this priority**: 健康数据是核心业务价值，录入后触发预警引擎，与成员管理同等重要。

**Independent Test**: 可通过录入→查询列表→统计的流程独立测试，验证分页和统计计算正确性。

**Acceptance Scenarios**:

1. **Given** 用户已登录且有家庭成员，**When** 录入血压数据（value1=收缩压, value2=舒张压），**Then** 记录保存成功
2. **Given** 用户已登录且有家庭成员，**When** 录入血糖数据（value1=血糖值），**Then** 记录保存成功
3. **Given** 用户已登录且有家庭成员，**When** 录入体脂数据（value1=体重, value2=体脂率），**Then** 记录保存成功
4. **Given** 用户有历史记录，**When** 按成员+类型+日期范围分页查询，**Then** 返回匹配的记录列表
5. **Given** 用户有历史记录，**When** 请求统计数据（period=week/month/year），**Then** 返回平均值、最大值、最小值、记录数

---

### User Story 4 - 自动预警 (Priority: P3)

录入健康数据后，系统根据预设阈值自动判断是否生成预警记录，用户可查看预警列表、标记已读、获取未读数量。

**Why this priority**: 预警是健康数据的价值延伸，依赖于记录录入，在记录模块之后实现。

**Independent Test**: 可通过录入异常数据→查看预警列表→标记已读的流程独立测试。

**Acceptance Scenarios**:

1. **Given** 录入收缩压 ≥180 或舒张压 ≥110，**When** 记录保存完成，**Then** 自动生成 high 级别预警
2. **Given** 录入收缩压 ≥140 或舒张压 ≥90，**When** 记录保存完成，**Then** 自动生成 medium 级别预警
3. **Given** 录入空腹血糖 ≥11.1，**When** 记录保存完成，**Then** 自动生成 high 级别预警
4. **Given** 录入空腹血糖 ≥7.0，**When** 记录保存完成，**Then** 自动生成 medium 级别预警
5. **Given** 男性体脂率 >25% 或女性体脂率 >33%，**When** 记录保存完成，**Then** 自动生成 medium 级别预警
6. **Given** 存在预警记录，**When** 请求未读预警数，**Then** 返回正确的未读数量
7. **Given** 存在预警记录，**When** 标记某条预警已读，**Then** 该预警的 isRead 变为 1

---

### User Story 5 - 数据共享授权 (Priority: P3)

用户可将家庭成员的健康数据共享给其他用户查看/编辑，也可查看他人共享给自己的数据，并可取消共享。

**Why this priority**: 共享功能增强家庭协作场景，但非核心流程，优先级较低。

**Independent Test**: 可通过创建共享→查看我共享的→查看共享给我的→取消共享的流程独立测试。

**Acceptance Scenarios**:

1. **Given** 两个用户都已注册，**When** 用户A将成员1共享给用户B（read权限），**Then** 共享授权创建成功
2. **Given** 用户A已共享数据，**When** 查询"我共享的"，**Then** 返回共享列表
3. **Given** 用户B被共享了数据，**When** 查询"共享给我的"，**Then** 返回被共享列表
4. **Given** 共享记录存在，**When** 取消共享，**Then** 共享记录删除
5. **Given** 重复共享同一成员给同一用户，**When** 创建共享，**Then** 因唯一键约束返回错误

---

### Edge Cases

- Token 过期或无效时，所有受保护接口返回 401
- 用户试图操作非自己的家庭成员/记录时，返回 403
- 并发录入同一成员数据时的数据一致性
- 删除成员时级联删除关联记录和预警
- 共享表中同一 owner+target+member 的唯一约束冲突处理

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: 系统必须支持用户注册，用户名唯一，密码使用 BCrypt 加密存储
- **FR-002**: 系统必须支持用户登录，验证通过后返回 JWT Token（有效期 7 天）和用户信息
- **FR-003**: 系统必须对除注册和登录外的所有接口进行 JWT Token 验证
- **FR-004**: 系统必须支持用户修改个人信息（昵称、性别、年龄、身高）
- **FR-005**: 系统必须支持用户修改密码（需验证旧密码）
- **FR-006**: 系统必须支持家庭成员的 CRUD 操作，成员数据与用户关联
- **FR-007**: 系统必须支持血压、血糖、体脂三种类型健康数据的录入
- **FR-008**: 系统必须支持按成员+类型+日期范围分页查询健康记录
- **FR-009**: 系统必须支持按周期（周/月/年）统计健康数据（均值、最大、最小、计数）
- **FR-010**: 系统必须在录入健康数据后自动调用预警规则引擎评估是否生成预警
- **FR-011**: 预警规则：血压三级阈值（≥130/85 低、≥140/90 中、≥180/110 高）
- **FR-012**: 预警规则：血糖三级阈值（≥6.1 低、≥7.0 中、≥11.1 高）
- **FR-013**: 预警规则：体脂率阈值（男性 >25%、女性 >33%，均为中等级）
- **FR-014**: 系统必须支持预警列表查询（支持按成员和已读状态筛选、分页）
- **FR-015**: 系统必须支持标记预警已读和获取未读预警数
- **FR-016**: 系统必须支持数据共享授权（创建、查询我共享的、查询共享给我的、取消）
- **FR-017**: 共享同一成员给同一用户不可重复（唯一约束）
- **FR-018**: 所有接口必须返回统一 JSON 响应格式 {code, message, data}
- **FR-019**: 系统必须配置 CORS 跨域支持，允许鸿蒙客户端访问
- **FR-020**: 系统必须提供全局异常处理，将异常转化为统一响应格式

### Key Entities

- **User（用户）**: 包含 userId, username, password(BCrypt), phone, nickname, gender, age, height, createdAt
- **FamilyMember（家庭成员）**: 包含 memberId, userId(外键→User), name, gender, age, relation, chronicDisease
- **HealthRecord（健康记录）**: 包含 recordId, memberId(外键→FamilyMember), recordType(blood_pressure/blood_sugar/body_fat), value1, value2, recordTime, note
- **AlertRecord（预警记录）**: 包含 alertId, memberId(外键→FamilyMember), recordId(外键→HealthRecord), alertType, alertLevel, alertMessage, isRead, createdAt
- **SharePermission（共享权限）**: 包含 shareId, ownerUserId(外键→User), targetUserId(外键→User), memberId(外键→FamilyMember), permissionType(read/edit), createdAt；唯一约束(ownerUserId, targetUserId, memberId)

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 19 个 API 接口全部实现并可正常响应
- **SC-002**: JWT Token 认证机制正常工作：未登录请求被拦截返回 401，已登录请求正常通过
- **SC-003**: 预警规则引擎在录入异常数据时正确生成预警记录（3种数据类型 × 3个阈值级别）
- **SC-004**: 数据库 5 张表成功创建，外键和唯一约束正确生效
- **SC-005**: 统一响应格式在所有接口（包括异常情况）中一致返回
- **SC-006**: SpringBoot 服务可成功启动并监听 8080 端口

## Assumptions

- MySQL 8.x 已安装并在 localhost:3306 运行，root 密码为 3059199927abc
- JDK 17 已安装并配置 JAVA_HOME
- Maven 已安装可用
- 前端鸿蒙项目已完成开发，只需后端接口可用即可联调
- 数据库 health_family 初始为空，由 init.sql 脚本创建

## Open Questions

- 无（文档已完整指定所有技术细节和接口规范）
