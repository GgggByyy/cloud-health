# 家庭健康管家元服务 — 完整开发方案

> **项目**：家庭健康管家元服务（Family Health Manager Meta Service）  
> **平台**：HarmonyOS NEXT（API 23 / compatibleSdkVersion 6.1.0）  
> **架构**：纯软件 · 前端 ArkTS + ArkUI · 后端 SpringBoot 3.x + MySQL 8.x  
> **团队**：关博元（组长/后端）、商宇童（前端）、王建宇（前端/测试）  
> **周期**：15 个工作日  
> **创建日期**：2025-07-13

---

## 目录

1. [项目概述](#1-项目概述)
2. [技术架构](#2-技术架构)
3. [目录结构规划](#3-目录结构规划)
4. [分阶段实现计划](#4-分阶段实现计划)
5. [编码规范](#5-编码规范)
6. [API 参考索引](#6-api-参考索引)
7. [测试策略](#7-测试策略)
8. [版本与备份规范](#8-版本与备份规范)
9. [风险管理](#9-风险管理)

---

## 1. 项目概述

### 1.1 核心功能

| 模块 | 功能 | 优先级 |
|------|------|--------|
| 用户认证 | 注册、登录、密码修改、个人信息管理 | P0 |
| 家庭成员管理 | 添加、编辑、删除家庭成员档案 | P0 |
| 健康数据管理 | 血压/血糖/体脂录入、查询、编辑、删除 | P0 |
| AI 风险预警 | 数据校验、风险等级判定、预警推送 | P0 |
| 家人共享 | 共享权限设置、共享数据查看 | P1 |
| 数据可视化 | 折线图/柱状图趋势展示 | P1 |
| 鸿蒙元服务 | 原子化服务卡片、分布式数据同步 | P2 |

### 1.2 数据模型（5 张表）

```
User (用户)
  ├── 1:N → FamilyMember (家庭成员)
  │           ├── 1:N → HealthRecord (健康记录)
  │           │           └── 1:0..1 → AlertRecord (预警记录)
  │           └── 1:N → SharePermission (共享权限)
  └── (共享权限中的被授权方)
```

---

## 2. 技术架构

### 2.1 前端（HarmonyOS 端）

| 层次 | 技术/组件 | 说明 |
|------|-----------|------|
| 语言 | ArkTS | TypeScript 超集 |
| UI框架 | ArkUI 声明式 | @Component + @State |
| 路由 | Router API | `router.pushUrl()` |
| 网络 | `@ohos.net.http` | HTTP 请求封装 |
| 数据存储 | Preferences / RelationalStore | 本地缓存 + 离线数据 |
| 分布式 | `@ohos.data.distributedDataObject` | 跨设备同步 |
| 元服务 | Service Widget (FormAbility) | 桌面卡片 |

### 2.2 后端（SpringBoot）

| 层次 | 技术 | 说明 |
|------|------|------|
| 语言 | JDK 17 | LTS 版本 |
| 框架 | SpringBoot 3.x + SpringMVC | RESTful API |
| ORM | MyBatis-Plus 3.5+ | 简化 CRUD |
| 数据库 | MySQL 8.x | InnoDB 引擎 |
| 认证 | JWT (jjwt) | 无状态鉴权 |
| 密码 | BCrypt | 单向加密 |
| 校验 | Jakarta Validation | JSR-303 |

### 2.3 通信规范

```
前端 [ArkTS]  ←—— HTTP/JSON ——→  [SpringBoot]  ←—— JDBC ——→  [MySQL]
                localhost:8080                                    3306
```

- 数据格式：JSON
- 编码：UTF-8
- 认证：Header `Authorization: Bearer <token>`
- 分页：`page` + `size` 参数，返回 `{ total, records, page, size }`

---

## 3. 目录结构规划

### 3.1 前端目录（entry/src/main/ets/）

```
ets/
├── entryability/
│   └── EntryAbility.ets          # [已有] 应用入口
├── entrybackupability/
│   └── EntryBackupAbility.ets    # [已有] 备份能力
├── pages/                        # 页面目录
│   ├── Index.ets                 # [已有] 启动页 → 改为欢迎页
│   ├── LoginPage.ets             # [新建] 登录注册页
│   ├── HomePage.ets              # [新建] 首页仪表盘
│   ├── RecordPage.ets            # [新建] 数据录入页
│   ├── MemberPage.ets            # [新建] 家庭成员管理页
│   ├── ProfilePage.ets           # [新建] 个人中心页
│   ├── DataDetailPage.ets        # [新建] 数据详情/趋势图页
│   └── AlertListPage.ets         # [新建] 预警记录列表页
├── components/                   # [新建] 公共组件目录
│   ├── HealthCard.ets            # 健康数据概览卡片
│   ├── AlertBadge.ets            # 预警角标
│   ├── TrendChart.ets            # 趋势图表（封装图表库）
│   ├── DataInputForm.ets         # 数据录入表单
│   ├── MemberCard.ets            # 家庭成员卡片
│   └── LoadingView.ets           # 加载状态组件
├── services/                     # [新建] 服务层
│   ├── HttpService.ets           # HTTP 请求封装
│   ├── ApiService.ets            # API 接口定义
│   ├── UserService.ets           # 用户相关 API
│   ├── MemberService.ets         # 成员相关 API
│   ├── RecordService.ets         # 健康记录 API
│   ├── AlertService.ets          # 预警相关 API
│   └── ShareService.ets          # 共享相关 API
├── models/                       # [新建] 数据模型
│   ├── User.ets                  # 用户模型
│   ├── FamilyMember.ets          # 家庭成员模型
│   ├── HealthRecord.ets          # 健康记录模型
│   ├── AlertRecord.ets           # 预警记录模型
│   └── ApiResponse.ets           # 统一 API 响应模型
├── common/                       # [新建] 工具类
│   ├── Constants.ets             # 常量（后端地址、配置）
│   ├── ValidatorUtils.ets        # 数据校验工具
│   └── DateUtils.ets             # 日期格式化工具
├── widgets/                      # [新建] 元服务卡片
│   └── HealthWidget.ets          # 桌面健康卡片
└── widget/                       # [新建] FormAbility
    └── pages/
        └── HealthCardPage.ets    # 卡片页面
```

### 3.2 前端资源（entry/src/main/resources/）

```
resources/
├── base/
│   ├── element/
│   │   ├── color.json            # [修改] 添加主题色
│   │   ├── string.json           # [修改] 添加应用文案
│   │   └── float.json            # [已有]
│   ├── media/                    # [已有] 图标资源
│   └── profile/
│       ├── main_pages.json       # [修改] 注册所有页面路由
│       └── form_config.json      # [新建] 元服务卡片配置
└── rawfile/                      # [已有]
```

### 3.3 关键配置文件

| 文件 | 说明 |
|------|------|
| `entry/src/main/module.json5` | 模块配置（需添加 FormAbility） |
| `build-profile.json5` | 构建配置（目标 SDK 6.1.1） |
| `AppScope/app.json5` | 应用配置（bundleName、版本号） |
| `entry/src/main/resources/base/profile/main_pages.json` | 页面路由注册表 |

---

## 4. 分阶段实现计划

### 阶段 0：项目初始化（第 1-2 天）

#### 任务 0.1：修改应用基础配置
- [ ] 修改 `AppScope/app.json5`：
  - `bundleName`: `com.example.myapplication` → `com.healthfamily.manager`
  - `label`: 改为 `"家庭健康管家"`
- [ ] 修改 `entry/src/main/resources/base/element/string.json`：添加应用名称资源
- [ ] 修改 `entry/src/main/resources/base/profile/main_pages.json`：当前仅 `pages/Index`

#### 任务 0.2：创建目录结构
- [ ] 在 `ets/` 下创建 `components/`、`services/`、`models/`、`common/`、`widgets/`
- [ ] 在 `widget/` 下创建 `pages/`

#### 任务 0.3：创建数据模型层（models/）
- [ ] `User.ets` — 用户实体
- [ ] `FamilyMember.ets` — 家庭成员实体
- [ ] `HealthRecord.ets` — 健康记录实体
- [ ] `AlertRecord.ets` — 预警记录实体
- [ ] `ApiResponse.ets` — 统一响应包装 `{ code, message, data }`

#### 任务 0.4：创建工具类层（common/）
- [ ] `Constants.ets` — 后端 BaseURL、常量定义
- [ ] `ValidatorUtils.ets` — 血压/血糖/体脂校验函数
- [ ] `DateUtils.ets` — 日期格式化

#### 任务 0.5：创建服务层基础（services/）
- [ ] `HttpService.ets` — 封装 `@ohos.net.http`，统一处理 Token、错误
- [ ] `ApiService.ets` — 定义所有 API 端点常量

---

### 阶段 1：用户认证模块（第 3-4 天）

> **依赖**：阶段 0 完成

#### 任务 1.1：用户服务层
- [ ] `UserService.ets` — `login()`, `register()`, `getUserInfo()`, `updateProfile()`, `changePassword()`

#### 任务 1.2：登录注册页面
- [ ] `LoginPage.ets` — 登录表单（用户名 + 密码）+ 注册入口
- [ ] 注册子页面（可在 LoginPage 内切换）：确认密码、手机号
- [ ] 表单校验（非空、密码长度 ≥ 6）
- [ ] 登录成功 → 存储 Token → 跳转 HomePage

#### 任务 1.3：路由配置
- [ ] 修改 `main_pages.json` 添加 `pages/LoginPage`、`pages/HomePage`
- [ ] 修改 `Index.ets`：判断登录状态 → 有 Token 跳 HomePage，无 Token 跳 LoginPage

#### 任务 1.4：后端用户接口开发
- [ ] `POST /api/v1/user/register` — 注册
- [ ] `POST /api/v1/user/login` — 登录（返回 JWT Token）
- [ ] `GET /api/v1/user/info` — 获取当前用户信息
- [ ] `PUT /api/v1/user/profile` — 修改个人信息
- [ ] `PUT /api/v1/user/password` — 修改密码

---

### 阶段 2：家庭档案与健康数据录入（第 5-7 天）

> **依赖**：阶段 1 完成

#### 任务 2.1：家庭成员服务层
- [ ] `MemberService.ets` — `getList()`, `add()`, `update()`, `delete()`
- [ ] `Member.ets` 数据模型

#### 任务 2.2：家庭成员页面
- [ ] `MemberPage.ets` — 成员卡片列表 + 添加按钮
- [ ] 添加/编辑弹窗表单
- [ ] `MemberCard.ets` 组件

#### 任务 2.3：健康数据服务层
- [ ] `RecordService.ets` — `add()`, `getList()`, `update()`, `delete()`, `getStats()`
- [ ] `HealthRecord.ets` 数据模型

#### 任务 2.4：数据录入页面
- [ ] `RecordPage.ets` — 选择成员 + 选择类型（血压/血糖/体脂）+ 表单
- [ ] `DataInputForm.ets` 组件（根据类型动态切换输入项）
- [ ] 前端校验（调用 `ValidatorUtils`）
- [ ] 保存成功提示 + 返回首页

#### 任务 2.5：首页仪表盘
- [ ] `HomePage.ets` — 顶部成员切换 + 健康数据概览卡片
- [ ] `HealthCard.ets` 组件（展示最新数据 + 预警状态色）
- [ ] 底部导航栏（首页/录入/家人/我的）

#### 任务 2.6：后端接口开发
- [ ] `POST/GET/PUT/DELETE /api/v1/member` — 家庭成员 CRUD
- [ ] `POST /api/v1/record` — 录入健康数据
- [ ] `GET /api/v1/record/list` — 分页查询
- [ ] `PUT/DELETE /api/v1/record/{id}` — 修改/删除记录
- [ ] `GET /api/v1/record/stats` — 统计数据

---

### 阶段 3：AI 预警 + 数据可视化（第 8-10 天）

> **依赖**：阶段 2 完成

#### 任务 3.1：预警服务层
- [ ] `AlertService.ets` — `getList()`, `markRead()`, `getUnreadCount()`
- [ ] `AlertRecord.ets` 数据模型

#### 任务 3.2：预警功能
- [ ] `AlertBadge.ets` 组件 — 在首页和卡片上显示
- [ ] `AlertListPage.ets` — 预警列表 + 标记已读
- [ ] 首页集成预警角标

#### 任务 3.3：数据可视化
- [ ] `TrendChart.ets` 组件 — 封装第三方图表库或 Canvas 绘制
- [ ] `DataDetailPage.ets` — 选择指标 + 时间范围 → 展示折线图 + 统计文字
- [ ] 在 HealthCard 点击跳转到 DataDetailPage

#### 任务 3.4：后端接口
- [ ] `GET /api/v1/alert/list` — 预警列表
- [ ] `PUT /api/v1/alert/{id}/read` — 标记已读
- [ ] `GET /api/v1/alert/unread-count` — 未读数
- [ ] 数据录入时自动触发预警评估（后端 Service 层）

---

### 阶段 4：家人共享 + 用户中心（第 11-12 天）

> **依赖**：阶段 3 完成

#### 任务 4.1：共享服务层
- [ ] `ShareService.ets` — `share()`, `getMyShared()`, `getSharedToMe()`, `cancel()`

#### 任务 4.2：共享功能页面
- [ ] 在 `ProfilePage.ets` 中添加"共享管理"入口
- [ ] 共享授权页面：选择成员 + 输入对方用户名 + 选择权限
- [ ] "共享给我的"列表页面：查看授权方数据
- [ ] 取消共享功能

#### 任务 4.3：个人中心完善
- [ ] `ProfilePage.ets` — 个人信息展示 + 修改入口 + 修改密码 + 预警记录 + 共享管理 + 退出登录
- [ ] 底部 TabBar 导航完善

#### 任务 4.4：后端接口
- [ ] `POST /api/v1/share` — 创建共享
- [ ] `GET /api/v1/share/my-shared` — 我共享出去的
- [ ] `GET /api/v1/share/shared-to-me` — 共享给我的
- [ ] `DELETE /api/v1/share/{id}` — 取消共享

---

### 阶段 5：鸿蒙元服务 + 联调测试（第 13-15 天）

> **依赖**：阶段 4 完成

#### 任务 5.1：元服务卡片
- [ ] `module.json5` 添加 `FormExtensionAbility` 配置
- [ ] `form_config.json` 卡片配置（2×2 尺寸）
- [ ] `HealthWidget.ets` / `HealthCardPage.ets` 卡片 UI
- [ ] 卡片数据更新逻辑（定时刷新）

#### 任务 5.2：分布式数据同步
- [ ] 调研 `@ohos.data.distributedDataObject` API（调用 harmonyos-knowledge skill）
- [ ] 实现同一华为账号下健康数据跨设备同步

#### 任务 5.3：全量联调
- [ ] 前后端接口逐一验证
- [ ] 异常场景测试（网络断开、Token 过期、空数据）
- [ ] 修复 Bug

#### 任务 5.4：测试与文档
- [ ] 执行测试用例表（27 条）
- [ ] 性能测试（接口响应时间 < 500ms）
- [ ] 编写测试报告
- [ ] 录制演示视频

---

## 5. 编码规范

### 5.1 ArkTS 命名规范

| 类型 | 规范 | 示例 |
|------|------|------|
| 文件名 | PascalCase | `LoginPage.ets`、`HttpService.ets` |
| 组件名 | PascalCase（struct） | `struct HealthCard` |
| 变量/函数 | camelCase | `userName`、`fetchData()` |
| 常量 | UPPER_SNAKE_CASE | `BASE_URL`、`MAX_RETRY` |
| 接口/类型 | PascalCase | `interface ApiResponse<T>` |

### 5.2 文件组织规范

- 每个文件只包含一个主要的 `@Component` struct 或一个 Service 类
- 页面文件放在 `pages/`，可复用组件放在 `components/`
- 网络请求统一通过 `services/HttpService` 发出，不直接在页面中使用 `http.createHttp()`

### 5.3 API 调用规范

```typescript
// ✅ 推荐：通过 Service 层调用
import { UserService } from '../services/UserService';
const result = await UserService.login(username, password);

// ❌ 禁止：页面直接调用底层 http
// http.createHttp().request(...)
```

### 5.4 状态管理规范

- 页面级状态用 `@State`
- 跨组件共享状态用 `@Provide` / `@Consume` 或 `LocalStorage`
- 全局配置用 `AppStorage`

### 5.5 编译验证规范 ⚠️

> **每次代码改动完成后，必须执行编译验证，编译成功才算任务完成！**

- 首选方式：DevEco Studio → Build → Build Hap(s)，确认 Build Output 显示 SUCCESS
- 命令行方式（如已配置 SDK）：项目根目录执行 `hvigorw assembleHap --mode module -p module=entry@default -p product=default --no-daemon`
- 编译失败 → 立即分析错误并修复 → 重新编译 → 直到通过
- 编译通过后才签署 `complete_step`
- 当前环境需通过 DevEco Studio IDE 手动编译

---

## 6. API 参考索引

> **核心原则**：开发时如对以下 API 存在任何不确定，必须使用 `/harmonyos-knowledge` 技能查询官方知识库！

### 6.1 常用 ArkUI 组件

| 组件 | 用途 | 查询关键词 |
|------|------|-----------|
| `Text` | 文本显示 | ArkUI Text 组件 |
| `TextInput` | 文本输入框 | ArkUI TextInput |
| `Button` | 按钮 | ArkUI Button |
| `Column` / `Row` | 布局容器 | ArkUI Column Row 布局 |
| `List` / `ListItem` | 列表 | ArkUI List 组件 |
| `TabContent` / `Tabs` | 底部导航 | ArkUI Tabs 底部导航 |
| `Chart` (三方库) | 图表 | Charts 组件使用 |
| `FormLinkInfo` | 元服务卡片 | 元服务 FormLink |

### 6.2 常用系统 API

| API | 用途 | 查询关键词 |
|-----|------|-----------|
| `@ohos.net.http` | HTTP 请求 | HTTP 网络请求 |
| `@ohos.router` | 页面路由 | Router 路由跳转 |
| `@ohos.data.preferences` | 本地存储 | Preferences 轻量存储 |
| `@ohos.data.distributedDataObject` | 分布式同步 | 分布式数据对象 |
| `@ohos.app.form.formHost` | 元服务宿主 | Form 元服务 |
| `@ohos.app.form.formBindingData` | 卡片数据绑定 | FormBindingData |

---

## 7. 测试策略

### 7.1 测试分层

| 层级 | 工具 | 覆盖范围 |
|------|------|----------|
| 单元测试 | `@ohos/hypium` | 工具函数（校验、格式化） |
| 组件测试 | `@ohos/hamock` | 独立组件渲染 |
| 接口测试 | Postman / curl | 所有后端 API |
| 集成测试 | 手动 + 模拟器 | 完整业务流程 |
| 设备测试 | 真机（可选） | 真实环境验证 |

### 7.2 核心测试场景

1. 注册 → 登录 → Token 存储 → 自动登录
2. 添加成员 → 录入血压 → 校验异常值 → 预警触发
3. 共享授权 → 被授权方查看数据
4. 网络断开 → 错误提示 → 重连恢复
5. 桌面卡片点击 → 跳转 APP 对应页面

---

## 8. 版本与备份规范

### 8.1 备份触发条件

> ⚠️ **修改涉及 2 个及以上文件时，必须先创建备份！**

### 8.2 备份流程

1. 在 `Versions/` 下创建 `v{主版本}.{次版本}-{描述}/` 文件夹
2. 复制当前完整前端项目文件到该文件夹
3. 在 `Versions/index.json` 中记录备份条目
4. 备份后方可开始本次修改

### 8.3 备份索引格式

参见 `Versions/index.json`：
```json
{
  "versions": [
    {
      "id": "v1.0-initial",
      "date": "2025-07-13",
      "description": "项目初始空模板（DevEco Studio 创建）",
      "filesChanged": [],
      "status": "baseline"
    }
  ]
}
```

### 8.4 项目结构文件

每次新增文件/功能后，必须更新 `PROJECT_STRUCTURE.md`，记录当前完整目录树。

---

## 9. 风险管理

| 风险 | 概率 | 影响 | 缓解措施 |
|------|------|------|----------|
| ArkTS 语法不熟悉 | 中 | 高 | 第3-4天集中学习，随时调用 harmonyos-knowledge skill |
| 图表库不可用 | 中 | 中 | 备选方案：Canvas 手绘简单折线图 |
| 分布式同步 API 复杂 | 高 | 低 | P2 优先级，时间不够可降级为手动同步 |
| 后端联调网络问题 | 低 | 中 | 统一使用 localhost，Postman 预先验证接口 |
| 3人团队任务过重 | 中 | 中 | P2 功能可裁剪，优先保证 P0/P1 完整 |

---

> **本文档生效日期**：2025年7月13日  
> **下次审阅**：每完成一个阶段后更新进度
