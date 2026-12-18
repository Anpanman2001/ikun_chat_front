---
name: project-rules
description: chatfront 项目主规则 — 分层架构、依赖方向、路由、UI/资源/本地化、Dart 规范、禁止模式与强制验证门禁。修改任何 Dart / ARB / pubspec 文件前必须遵循。
applyTo: "**/*.dart,**/*.arb,pubspec.yaml"
---

# chatfront 项目主规则

## 1. 行为准则

- 修改代码前先阅读本文件；使用 IDE 符号查找 / `grep` / `glob` 定位符号、调用链和影响范围。
- 禁止虚构不存在的类、方法、路由或设计 Token；不确定时先查证源码。
- 保持最小正确改动；不得顺带重构无关代码或改动生成文件。
- 任意 Dart 文件改动均触发 `code-review` 技能；涉及 3 个及以上顶层区域时委派 `arch-review` Agent。
- 完成代码改动前必须执行 `flutter analyze` 和 `flutter build apk --debug`。
- 测试目前不是强制门禁，但行为变更应说明未覆盖测试的风险。

## 2. 项目身份与架构

- 项目：`chatfront`，Flutter 聊天应用（Android 为主要构建目标）。
- Android 包名：`com.sjh.chatfront`；Dart SDK `^3.9.2`。
- 状态管理：Provider + ChangeNotifier；网络：Dio（封装为 `ApiClient` 单例）。
- UI：`lib/uikit` 主题系统（`AppThemeProviding` / `AppPalette` / `AppColorSet` / `AppThemeScope`）。

## 3. 依赖方向（强制单向）

```text
Page / Widget -> ChangeNotifier Controller -> Repository -> ApiClient
                         |                       |
                         +-> core storage       +-> core network

features -> core + uikit + models + l10n
app -> features + core + uikit
```

- `lib/core` 与 `lib/uikit` 禁止反向导入 `lib/features`。
- `uikit/` 为设计系统，禁止依赖 `core/` 的业务基础设施（network / storage）。
- 页面不得直接调用 `ApiClient`；网络请求封装在对应 feature 的 Repository（`service/`）。
- Repository 不持有 `BuildContext`，不直接展示 UI。
- Controller 管理页面状态与业务编排，状态变化通过 `notifyListeners()` 发布。
- 跨 feature 复用能力应下沉到 `core`；禁止 feature 间直接引用内部页面、Controller 或 Repository。
- `models/*.g.dart` 与 `l10n/app_localizations*.dart` 为生成产物，禁止手改；变更须改源（`models/*.dart`、`l10n/*.arb`）后重新生成。`.arb` 本身是可手改的源文件。

## 4. 路由

- Flutter 内部路由统一定义在 `AppRoutes`（`core/router/app_routes.dart`：`/login` `/register` `/main`），由 `ChatApp._onGenerateRoute` 构造。
- 禁止在业务代码中新增散落的字符串路由；新增页面须在 `AppRoutes` 注册并在 `ChatApp._onGenerateRoute` 处理。
- `navigatorKey` 用于 Widget 树外的跳转（如登录态失效回登录页）。

## 5. UI、资源与本地化

- 业务页面优先复用 `uikit` 主题 Token：`context.appColor(AppColorSet.xxx)`、`context.appTypography(...)`、`context.appShape(...)`。禁止新增硬编码视觉值。
- 用户可见文案必须进入 `lib/l10n/app_zh.arb` 与 `app_en.arb`（key 中英同步），再经 `flutter gen-l10n` 生成，禁止硬编码文案。
- 新增资源必须登记到 `pubspec.yaml` 覆盖的目录，并确认 Android 可加载。

## 6. Dart 与 Flutter 规范

- 遵循 `analysis_options.yaml`：`flutter_lints` + `always_declare_return_types`、`avoid_print`、`prefer_final_locals`、`unnecessary_this`、`sort_child_properties_last`；其余按现有风格（单引号、合理行宽）。
- 异步使用 `BuildContext` 前必须检查 `mounted`；订阅、Controller、Observer 和 Listener 必须在 `dispose` 中释放。
- 禁止在 `build` 中发起网络请求、写存储、注册监听或执行埋点副作用。
- 日志统一使用 `AppLogger.debug/error`；禁止 `print`；禁止记录 token、验证码、完整手机号、邮箱等敏感信息。
- token 当前通过 `AuthController` 存于 `SharedPreferences`，不得写入日志或明文输出。
- 网络调用使用 `ApiClient` 与 `ApiResult`，禁止 feature 自建 Dio 实例；`Authorization` header 由 `ApiClient._request` 注入。

## 7. 命名约定

- 页面：`{Feature}Page`（文件 `{feature}_page.dart`）；Controller：`{Feature}Controller`（`ChangeNotifier`）；Repository：`{Feature}Repository`。
- 文件与目录一律 snake_case。
- 私有成员 `_camelCase`；常量优先 `static const` 或顶层 `const`（小驼峰）。
- 路由常量集中在 `AppRoutes`，路径以 `/` 开头小驼峰。

## 8. 构建与校验（强制门禁）

```bash
flutter analyze
flutter build apk --debug
```

- 两项均为代码改动完成前的必执行门禁。
- 生成产物变更需先完成对应生成步骤，再执行门禁。
- 运行时行为类问题（播放/seek、手势、动画、原生通道、生命周期、真机网络）还须执行设备验证门禁：
  1. 先在已连接 Android 设备上复现并留存证据（截图 / logcat / 日志值），不得仅凭代码推理下结论；
  2. 修复后重新安装并用同一操作复验，留存结果证据；
  3. 提交说明中写明「操作 → 修复前现象 → 修复后现象」。
- 单元测试通过、静态分析通过、代码推理正确均不能替代真机验证；未完成真机验证不得宣称「已修复」，也不得作为完整改动提交/推送。
- 设备不可用时须明确标注「待真机验证」，未经用户确认不得按「已修复」提交。
- 症状可能来自媒体文件、后端数据或平台实现时，须做 A/B 对照（替换素材 / 服务 / 构建）排除非代码因素。

## 9. UI/UX 设计确认门禁

- 涉及 UI/UX 重设计时，在用户明确确认最终设计方案之前，不得修改 Flutter 业务代码。
- 设计阶段只交付设计稿与规范（Penpot 画板、Token、组件、信息架构），不落地到 `lib/features/` 或 `lib/uikit/`。
- 用户明确确认最终 UI/UX 后，才可按定稿方案改代码；未确认时停在设计交付并请求确认。
