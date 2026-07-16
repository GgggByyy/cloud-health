# 项目结构文件 — 家庭健康管家元服务

> **最后更新**：2025-07-09  
> **当前阶段**：v2.0 全面重构完成  
> **版本**：v2.0-visual-refactor

---

## 完整目录树

```
Harmony_Class/                          # 项目根目录
├── .gitignore
├── .hvigor/                            # [构建缓存] Hvigor 构建系统
│   ├── cache/
│   ├── dependencyMap/
│   └── outputs/
├── AppScope/                           # 应用全局配置
│   ├── app.json5                       # 应用ID、版本号、图标
│   └── resources/
│       └── base/
│           ├── element/
│           │   └── string.json
│           └── media/
│               ├── background.png
│               ├── foreground.png
│               └── layered_image.json
├── Versions/                           # [备份] 版本备份目录
│   └── index.json                      # 备份索引
├── build-profile.json5                 # 构建配置（SDK版本）
├── code-linter.json5                   # 代码检查配置
├── DEVELOPMENT_PLAN.md                 # [本文档] 完整开发方案
├── PROJECT_STRUCTURE.md                # [本文档] 项目结构文件
├── entry/                              # 主模块
│   ├── .gitignore
│   ├── build-profile.json5
│   ├── hvigorfile.ts
│   ├── obfuscation-rules.txt
│   ├── oh-package.json5
│   └── src/
│       ├── main/
│       │   ├── ets/
│       │   │   ├── entryability/
│       │   │   │   └── EntryAbility.ets          # 应用入口 Ability
│       │   │   ├── entrybackupability/
│       │   │   │   └── EntryBackupAbility.ets     # 备份扩展能力
│       │   │   ├── pages/
│       │   │   │   └── Index.ets                  # 启动页（待改造为欢迎页）
│       │   │   ├── components/                    # [已建] 公共组件（空，待添加）
│       │   │   ├── services/
│       │   │   │   ├── HttpService.ets            # HTTP 请求封装
│       │   │   │   └── ApiService.ets             # API 端点（User/Member/Record/Alert/Share）
│       │   │   ├── models/
│       │   │   │   ├── User.ets                   # 用户模型
│       │   │   │   ├── FamilyMember.ets           # 家庭成员模型
│       │   │   │   ├── HealthRecord.ets           # 健康记录模型
│       │   │   │   ├── AlertRecord.ets            # 预警记录模型
│       │   │   │   └── ApiResponse.ets            # 统一响应模型 + 分页模型
│       │   │   ├── common/
│       │   │   │   ├── Constants.ets              # 全局常量（URL/阈值/Key）
│       │   │   │   ├── ValidatorUtils.ets         # 数据校验工具
│       │   │   │   └── DateUtils.ets              # 日期格式化工具
│       │   │   ├── widgets/                       # [已建] 元服务卡片（空，待添加）
│       │   │   └── widget/                        # [已建] FormAbility（空，待添加）
│       │   │       └── pages/
│       │   ├── module.json5                       # 模块配置
│       │   └── resources/
│       │       ├── base/
│       │       │   ├── element/
│       │       │   │   ├── color.json
│       │       │   │   ├── float.json
│       │       │   │   └── string.json
│       │       │   ├── media/
│       │       │   │   ├── background.png
│       │       │   │   ├── foreground.png
│       │       │   │   ├── layered_image.json
│       │       │   │   └── startIcon.png
│       │       │   └── profile/
│       │       │       ├── backup_config.json
│       │       │       └── main_pages.json        # 页面路由注册
│       │       ├── dark/
│       │       │   └── element/
│       │       │       └── color.json
│       │       └── rawfile/
│       ├── mock/
│       │   └── mock-config.json5
│       ├── ohosTest/                              # 自动化测试
│       │   ├── ets/test/
│       │   └── module.json5
│       └── test/                                  # 单元测试
│           ├── List.test.ets
│           └── LocalUnit.test.ets
├── hvigor/
│   ├── hvigor-config.json5
│   └── hvigorfile.ts
├── hvigorfile.ts
├── local.properties                              # 本地SDK路径
├── oh-package-lock.json5
├── oh-package.json5
└── oh_modules/                                   # [依赖] 三方库
    ├── .ohpm/
    └── @ohos/
        ├── hamock    # Mock 测试框架
        └── hypium    # 单元测试框架
```

---

## 文件状态一览

| 文件 | 状态 | 说明 |
|------|------|------|
| `entry/src/main/ets/pages/Index.ets` | ✅ 已改 | 启动页，判断登录状态自动跳转 |
| `entry/src/main/ets/pages/LoginPage.ets` | ✅ 新建 | 登录/注册页面（含 Mock 调试登录） |
| `entry/src/main/ets/pages/HomePage.ets` | ✅ 已改 | 首页仪表盘 + 5栏悬浮式底部页签（HdsTabs） |
| `entry/src/main/ets/pages/RecordPage.ets` | ✅ 新建 | 健康数据录入页（血压/血糖/体脂） |
| `entry/src/main/ets/pages/DataDetailPage.ets` | ✅ 新建 | 数据详情/趋势图页面 |
| `entry/src/main/ets/pages/ProfilePage.ets` | ✅ 新建 | 预警中心独立页面 |
| `entry/src/main/ets/pages/SettingsPage.ets` | ✅ 新建 | 设置页（账号/共享管理/退出） |
| `entry/src/main/ets/entryability/EntryAbility.ets` | ✅ 已改 | 应用入口，开启沉浸式全屏 + 颜色模式 |
| `AppScope/app.json5` | ✅ 已改 | bundleName → com.healthfamily.manager |
| `entry/src/main/resources/base/profile/main_pages.json` | ✅ 已改 | 注册 7 个页面路由 |
| `entry/src/main/resources/base/element/string.json` | ✅ 已改 | 添加应用文案 |
| `entry/src/main/resources/base/element/color.json` | ✅ 已改 | 添加主题色/危险色/警告色等 9 个颜色 |
| `ets/models/` | ✅ 已建 | 5个数据模型（User/FamilyMember/HealthRecord/AlertRecord/ApiResponse） |
| `ets/common/` | ✅ 已建 | 3个工具（Constants/ValidatorUtils/DateUtils） |
| `ets/services/HttpService.ets` | ✅ 新建 | HTTP 封装（Token/超时/JSON/错误处理） |
| `ets/services/ApiService.ets` | ✅ 新建 | User/Member/Record/Alert/Share 五个服务类 + MockService |
| `ets/components/` | ✅ 已建 | 5个Tab内容组件（Dashboard/Entry/Member/Alert/Settings） |
| `ets/widgets/` | 🔜 待建 | 元服务卡片 UI（已创建，待添加卡片） |
| `ets/widget/pages/` | 🔜 待建 | FormAbility 卡片页（已创建，待添加） |

---

## 变更记录

| 日期 | 变更内容 | 涉及文件 |
|------|----------|----------|
| 2025-07-13 | 项目初始化（DevEco Studio 创建空项目） | 全部已有文件 |
| 2025-07-13 | 添加开发方案、结构文件、版本备份 | DEVELOPMENT_PLAN.md, PROJECT_STRUCTURE.md, Versions/ |
| 2025-07-13 | 阶段0完成：基础配置 + 5模型 + 3工具 + 2服务 | 修改4个配置文件 + 新建10个源文件（详见上表） |
| 2025-07-09 | 底部页签修复 v2：4项改进 — ①文件拆分（5组件+壳）②录入自动选成员 ③标题栏紧凑化 ④预警checkmark清除按钮 | HomePage.ets, 5个components/*.ets, PROJECT_STRUCTURE.md |
| 2025-07-09 | v2.0全面重构：首页Swiper+Gauge+DataPanel+Progress、家人增删管理、录入DatePicker/TimePicker、设置Toggle+关于 | DashboardContent, MemberContent, RecordPage, SettingsContent, PROJECT_STRUCTURE.md |
