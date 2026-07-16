# Tasks: 家庭健康管家后端服务

**Input**: Design documents from `spec/health-family-backend/`
**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: 未明确要求测试，不生成测试任务。

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- 项目根目录: `C:\Users\wyw\Documents\xiangmu\backend\`
- Java源码: `backend/src/main/java/com/healthfamily/`
- 资源文件: `backend/src/main/resources/`

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: 项目初始化和基本结构搭建

- [X] T001 Create Maven project structure with pom.xml at backend/pom.xml
- [X] T002 [P] Create SpringBoot application entry point at backend/src/main/java/com/healthfamily/HealthFamilyApplication.java
- [X] T003 [P] Create application.yml configuration at backend/src/main/resources/application.yml
- [X] T004 Create init.sql database initialization script at backend/src/main/resources/sql/init.sql

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: 核心基础设施，所有用户故事依赖的前置组件

**⚠️ CRITICAL**: 在此阶段完成前，不能开始任何用户故事的实现

- [X] T005 [P] Create ApiResponse generic response class at backend/src/main/java/com/healthfamily/dto/ApiResponse.java
- [X] T006 [P] Create JwtConfig utility class at backend/src/main/java/com/healthfamily/config/JwtConfig.java
- [X] T007 [P] Create WebConfig CORS configuration at backend/src/main/java/com/healthfamily/config/WebConfig.java
- [X] T008 [P] Create MyBatisPlusConfig pagination plugin at backend/src/main/java/com/healthfamily/config/MyBatisPlusConfig.java
- [X] T009 [P] Create JwtInterceptor authentication interceptor at backend/src/main/java/com/healthfamily/common/JwtInterceptor.java
- [X] T010 [P] Create GlobalExceptionHandler at backend/src/main/java/com/healthfamily/exception/GlobalExceptionHandler.java
- [X] T011 Create User entity at backend/src/main/java/com/healthfamily/entity/User.java
- [X] T012 [P] Create FamilyMember entity at backend/src/main/java/com/healthfamily/entity/FamilyMember.java
- [X] T013 [P] Create HealthRecord entity at backend/src/main/java/com/healthfamily/entity/HealthRecord.java
- [X] T014 [P] Create AlertRecord entity at backend/src/main/java/com/healthfamily/entity/AlertRecord.java
- [X] T015 [P] Create SharePermission entity at backend/src/main/java/com/healthfamily/entity/SharePermission.java
- [X] T016 [P] Create UserMapper at backend/src/main/java/com/healthfamily/mapper/UserMapper.java
- [X] T017 [P] Create MemberMapper at backend/src/main/java/com/healthfamily/mapper/MemberMapper.java
- [X] T018 [P] Create RecordMapper at backend/src/main/java/com/healthfamily/mapper/RecordMapper.java
- [X] T019 [P] Create AlertMapper at backend/src/main/java/com/healthfamily/mapper/AlertMapper.java
- [X] T020 [P] Create ShareMapper at backend/src/main/java/com/healthfamily/mapper/ShareMapper.java

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel

---

## Phase 3: User Story 1 - 用户注册与登录 (Priority: P1) 🎯 MVP

**Goal**: 实现用户注册、登录、查看信息、修改个人信息、修改密码 5 个接口

**Independent Test**: 注册→登录→获取用户信息→修改个人信息→修改密码的完整流程

### Implementation for User Story 1

- [X] T021 [US1] Create LoginRequest DTO at backend/src/main/java/com/healthfamily/dto/LoginRequest.java
- [X] T022 [P] [US1] Create RegisterRequest DTO at backend/src/main/java/com/healthfamily/dto/RegisterRequest.java
- [X] T023 [P] [US1] Create ChangePasswordRequest DTO at backend/src/main/java/com/healthfamily/dto/ChangePasswordRequest.java
- [X] T024 [US1] Implement UserService with register/login/getInfo/updateProfile/changePassword at backend/src/main/java/com/healthfamily/service/UserService.java
- [X] T025 [US1] Implement UserController with 5 endpoints at backend/src/main/java/com/healthfamily/controller/UserController.java

**Checkpoint**: At this point, User Story 1 should be fully functional and testable independently

---

## Phase 4: User Story 2 - 家庭成员管理 (Priority: P2)

**Goal**: 实现家庭成员的添加、列表查询、编辑、删除 4 个接口

**Independent Test**: 添加成员→查询列表→编辑成员→删除成员的 CRUD 流程

### Implementation for User Story 2

- [X] T026 [US2] Implement MemberService with CRUD operations at backend/src/main/java/com/healthfamily/service/MemberService.java
- [X] T027 [US2] Implement MemberController with 4 endpoints at backend/src/main/java/com/healthfamily/controller/MemberController.java

**Checkpoint**: At this point, User Stories 1 AND 2 should both work independently

---

## Phase 5: User Story 3 - 健康数据录入与查询 (Priority: P2)

**Goal**: 实现健康数据录入、分页查询、修改、删除、统计 5 个接口

**Independent Test**: 录入血压/血糖/体脂数据→查询列表→统计数据→修改→删除的流程

### Implementation for User Story 3

- [X] T028 [US3] Implement RecordService with add/getList/update/delete/getStats at backend/src/main/java/com/healthfamily/service/RecordService.java
- [X] T029 [US3] Implement RecordController with 5 endpoints at backend/src/main/java/com/healthfamily/controller/RecordController.java

**Checkpoint**: At this point, User Stories 1, 2, AND 3 should all work independently

---

## Phase 6: User Story 4 - 自动预警 (Priority: P3)

**Goal**: 实现预警规则引擎、预警列表查询、标记已读、未读数量 3 个接口 + 预警自动生成逻辑

**Independent Test**: 录入异常健康数据→查看预警列表→标记已读→查看未读数量的流程

### Implementation for User Story 4

- [X] T030 [US4] Implement AlertRuleEngine with blood pressure/blood sugar/body fat evaluation rules at backend/src/main/java/com/healthfamily/common/AlertRuleEngine.java
- [X] T031 [US4] Integrate AlertRuleEngine call into RecordService.add() at backend/src/main/java/com/healthfamily/service/RecordService.java
- [X] T032 [US4] Implement AlertService with getList/markRead/getUnreadCount at backend/src/main/java/com/healthfamily/service/AlertService.java
- [X] T033 [US4] Implement AlertController with 3 endpoints at backend/src/main/java/com/healthfamily/controller/AlertController.java

**Checkpoint**: All user stories 1-4 should now be independently functional

---

## Phase 7: User Story 5 - 数据共享授权 (Priority: P3)

**Goal**: 实现创建共享、查看我共享的、查看共享给我的、取消共享 4 个接口

**Independent Test**: 创建共享→查看我共享的→查看共享给我的→取消共享的流程

### Implementation for User Story 5

- [X] T034 [US5] Create ShareRequest DTO at backend/src/main/java/com/healthfamily/dto/ShareRequest.java
- [X] T035 [US5] Implement ShareService with share/getMyShared/getSharedToMe/cancel at backend/src/main/java/com/healthfamily/service/ShareService.java
- [X] T036 [US5] Implement ShareController with 4 endpoints at backend/src/main/java/com/healthfamily/controller/ShareController.java

**Checkpoint**: All 5 user stories should now be independently functional

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: 跨用户故事的改进和收尾

- [X] T037 Execute init.sql to create database and tables on MySQL localhost:3306
- [X] T038 Verify all 19 API endpoints are wired correctly and JwtInterceptor excludes register/login paths
- [X] T039 Ensure all Controller methods return ApiResponse with correct code/message/data structure

---

## Phase 9: Verification

<!-- verification_scope: build-only -->

**Purpose**: Build and validate the project compiles and can start

- [X] T040 Build SpringBoot project with Maven (mvn compile) and fix any compilation errors
- [X] T041 Start SpringBoot application and verify it listens on port 8080

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3-7)**: All depend on Foundational phase completion
  - US1 (P1) first, then US2/US3 (P2) can proceed, then US4/US5 (P3)
- **Polish (Phase 8)**: Depends on all user stories being complete
- **Verification (Phase 9)**: Depends on Polish phase completion

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational - No dependencies on other stories
- **User Story 2 (P2)**: Can start after Foundational - Member depends on User entity but independently testable
- **User Story 3 (P2)**: Can start after Foundational - Record depends on Member entity but independently testable
- **User Story 4 (P3)**: Depends on US3 (RecordService must exist for AlertRuleEngine integration)
- **User Story 5 (P3)**: Can start after Foundational - Share depends on User+Member entities but independently testable

### Within Each User Story

- DTOs before Services
- Services before Controllers
- Entity integration before Service logic

### Parallel Opportunities

- T002, T003, T004 can run in parallel (different files)
- T005-T010, T011-T020 can all run in parallel within Foundational (different files)
- T021, T022, T023 can run in parallel (DTO files)
- US2 and US3 can potentially run in parallel after US1

---

## 📊 Dependency Graph

```mermaid
graph TD
    T001 --> T002
    T001 --> T003
    T001 --> T004
    T001 --> T011
    T005 & T006 & T007 & T008 & T009 & T010 --> T025
    T011 & T016 --> T024
    T024 --> T025
    T012 & T017 --> T026
    T026 --> T027
    T013 & T018 --> T028
    T028 --> T029
    T014 & T019 --> T030
    T030 --> T031
    T031 --> T028
    T032 --> T033
    T015 & T020 & T034 --> T035
    T035 --> T036
    T025 & T027 & T029 & T033 & T036 --> T037
    T037 --> T038
    T038 --> T039
    T039 --> T040
    T040 --> T041
```

---

## ⚡ Parallel Execution Guide

| Phase | Tasks | Required Files | Execution Notes |
|-------|-------|----------------|-----------------|
| Setup | T002, T003, T004 | Application.java, application.yml, init.sql | All independent, run in parallel |
| Foundational - DTO/Config | T005, T006, T007, T008, T009, T010 | dto/, config/, common/, exception/ | All independent files |
| Foundational - Entity | T011-T015 | entity/ | All independent entity files |
| Foundational - Mapper | T016-T020 | mapper/ | All independent mapper files |
| US1 - DTO | T021, T022, T023 | dto/LoginRequest.java, RegisterRequest.java, ChangePasswordRequest.java | All independent |
| US4 - Alert | T030, T032 | AlertRuleEngine.java, AlertService.java | Engine must complete before integrating into RecordService |

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational
3. Complete Phase 3: User Story 1 (User Auth)
4. **STOP and VALIDATE**: Test register/login/info/profile/password flow independently
5. Execute init.sql and start service to validate

### Incremental Delivery

1. Setup + Foundational → Foundation ready
2. US1 (认证) → 独立测试 → MVP
3. US2 (成员) → 独立测试 → 增量
4. US3 (记录) → 独立测试 → 增量
5. US4 (预警) → 独立测试 → 增量
6. US5 (共享) → 独立测试 → 增量
7. Polish → Verification → 完整后端可用

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- MySQL password: 3059199927abc (configured in application.yml)
