# 前端独立调试方案

## 方案概述

在 `HttpService` 层加入 Mock 拦截器，通过在 `Constants.ets` 中设置 `MOCK_MODE = true`，所有 API 调用返回模拟数据，无需后端即可走通全部流程。同时 LoginPage 增加"调试登录"按钮，一键跳过认证。

---

## 一、架构设计

```
页面层 (无需改动)
    ↓
ApiService.ets (无需改动)
    ↓
HttpService.ets  ←── 🔑 修改点：MOCK_MODE 时返回模拟数据
    ↓
┌──────────────┬──────────────┐
│  MOCK_MODE    │  MOCK_MODE    │
│  = true       │  = false      │
│  MockService  │  @ohos.net.http │
│  本地模拟数据  │  真实后端请求   │
└──────────────┴──────────────┘
```

## 二、修改清单

### 2.1 `Constants.ets` — 添加 Mock 开关

```typescript
/** Mock 模式：true=本地模拟数据，false=连真实后端 */
export const MOCK_MODE: boolean = true
```

### 2.2 `MockService.ets` — 新建模拟数据服务

为每个 API 端点返回符合 `ApiResponse<T>` 格式的模拟数据。

### 2.3 `HttpService.ets` — 添加 Mock 拦截

在 `request()` 方法开头检查 `MOCK_MODE`，若为 true 则调用 `MockService` 返回数据。

### 2.4 `LoginPage.ets` — 添加调试登录按钮

MOCK_MODE 时显示「调试登录」按钮，直接写入假 Token 并跳转首页。

---

## 三、预期效果

| 操作 | 模拟结果 |
|------|----------|
| 点击「调试登录」 | 直接进入 HomePage |
| 首页 | 显示 3 个家庭成员、健康数据卡片 |
| 录入血压 120/80 | 保存成功 Toast，返回首页刷新 |
| 录入血压 160/100 | 触发预警，首页角标 +1 |
| ProfilePage | 可查看预警列表、共享管理 |
| 改回 `MOCK_MODE = false` | 恢复真实后端请求 |

## 四、实施步骤

1. 新建 `services/MockService.ets`
2. 修改 `common/Constants.ets` 添加 `MOCK_MODE`
3. 修改 `services/HttpService.ets` 添加 Mock 拦截
4. 修改 `pages/LoginPage.ets` 添加调试登录入口
5. 编译验证
