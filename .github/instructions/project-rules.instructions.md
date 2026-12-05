---
name: project-rules
description: mystar_flutter 项目主规则 — 分层架构、依赖方向、路由与原生通信、UI/资源/本地化、Dart 规范、禁止模式与强制验证门禁。修改任何 Dart / ARB / pubspec 文件前必须遵循。
applyTo: "**/*.dart,**/*.arb,pubspec.yaml"
---

# mystar_flutter 项目主规则

## 1. 行为准则

- 修改代码前先阅读本文件；若本地存在 `.codegraph/` 索引且已安装 `codegraph` CLI，优先使用 CodeGraph 定位符号、调用链和影响范围（未安装或未建索引时，降级使用 IDE 符号查找 / `grep` / `glob`）：
  - `codegraph query <符号>` 定位定义；`codegraph callers` / `codegraph callees` 看调用关系；
  - `codegraph impact <符号>` 评估改动影响面；索引过期先 `codegraph sync`。
- 禁止虚构不存在的类、方法、路由、原生 API 或设计 Token；不确定时先查证源码。
- 保持最小正确改动；不得顺带重构无关代码或改动生成文件。
- 任意 Dart 文件改动均触发 `mystar-code-review` 技能；涉及 3 个及以上顶层区域时委派 `arch-review` Agent。
- 完成代码改动前必须执行 `flutter analyze` 和 `flutter build ios --release --no-codesign`。
- 测试目前不是强制门禁，但行为变更应说明未覆盖测试的风险。

## 2. 项目身份与架构

- 项目：`mystar_flutter`，MyStar 原生宿主（Android / iOS / HarmonyOS）使用的 Flutter add-to-app 模块。
- 命名空间：`com.mystar.flutter`；Dart SDK `>=3.6.0 <4.0.0`。
- 状态管理：Provider + ChangeNotifier；网络：Dio（封装为 `DioClient` 单例）。
- 原生通信：Pigeon 生成接口，由 `NativeChannel` 聚合。
- UI：自研 `lib/uikit` 设计系统（MB 前缀），支持 Mercedes classic / Max 主题。

## 3. 依赖方向（强制单向）

```text
Page / Widget -> ChangeNotifier Controller -> Repository -> DioClient
                         |                       |
                         +-> core storage       +-> core network

features -> core -> generated Pigeon API
features -> uikit
app -> features + core + uikit
```

- `lib/core` 与 `lib/uikit` 禁止反向导入 `lib/features`。
- `uikit/` 为纯设计系统，禁止依赖 `core/` 的业务基础设施（network / storage / channel）。
- 页面不得直接调用 `DioClient`；网络请求封装在对应 feature 的 Repository（`service/`）。
- Repository 不持有 `BuildContext`，不直接展示 UI。
- Controller 管理页面状态与业务编排，状态变化通过 `notifyListeners()` 发布。
- 跨 feature 复用能力应下沉到 `core`；禁止 feature 间直接引用内部页面、Controller 或 Repository。
- `lib/generated/**` 与 `lib/l10n/app_localizations*.dart` 为生成产物，禁止手改；变更须改源（`lib/pigeons/channel_model.dart`、`lib/l10n/*.arb`）后重新生成。`.arb` 本身是可手改的源文件。

## 4. 路由与原生通信

- Flutter 内部路由统一定义在 `AppRoutes`（`app.dart`：`/splash` `/login` `/otp` `/adasCenter` `/adasStatistical`），由 `MyAppContent._buildRoute` 构造。
- 禁止在业务代码中新增散落的字符串路由；遗留字符串路由应在相关改动中迁移到 `AppRoutes`。
- 初始路由由原生宿主决定：`platformDispatcher.defaultRouteName` + `NativeChannel.resolveInitialRoute(...)`。
- 原生宿主导航与能力通过 Pigeon 接口和 `NativeChannel` 访问；禁止新增裸 `MethodChannel` / `EventChannel` 或绕过 `NativeChannel` 直接调用生成 Host API。
- 修改 `lib/pigeons/channel_model.dart` 后必须同步重新生成 Dart、Kotlin、Swift、ETS 四端代码并检查签名一致性，同时通知原生三端。
- 页面可见性依赖 `NativeChannel.registerFlutterPageResumedCallback`；`dispose` 时务必 `unregister`。

## 5. UI、资源与本地化

- 业务页面优先使用 UIKit 组件：`MBText`、`MBPrimaryButton`、`MBSecondaryButton`、`MBCard`、`MBDialogue`、`MBSnackBar` 等，勿重复造轮子。
- 颜色、字体、渐变、阴影、形状必须来自主题系统：`MBColorSet.<token>.value()`（最常用）、`MBUIKitManager.shared`（无 context 场景）、`MBUIKit.of(context)`（依赖重建）。禁止新增硬编码视觉值。
- 图片路径集中在 `ImageAsset`（`core/utils/image_asset.dart`），禁止业务 Widget 中新增裸 `assets/...` 字符串。
- 用户可见文案必须进入 `lib/l10n/app_en.arb` 与 `app_zh.arb`（key 中英同步），再经 `flutter gen-l10n` 生成，禁止硬编码文案。
- 新增资源必须登记到 `pubspec.yaml` 覆盖的目录，并确认 Android/iOS/HarmonyOS 均可加载。

## 6. Dart 与 Flutter 规范

- 遵循 `analysis_options.yaml`：单引号、相对导入、显式返回类型（函数返回值与参数必须显式声明类型；局部变量优先 `final` + 推断）、100 字符行宽、严格类型检查。
- 异步使用 `BuildContext` 前必须检查 `mounted`；订阅、Controller、Observer 和 Listener 必须在 `dispose` 中释放。
- 禁止在 `build` 中发起网络请求、写存储、注册监听或执行埋点副作用。
- 日志统一使用 `AppLogger.create(tag: ...)`；禁止 `print`；禁止记录 token、验证码、完整手机号、邮箱、VIN 或请求凭证。
- token 使用 `SecureStore`；普通缓存使用 `PreferencesStore`，不得混用。
- 网络调用使用 `DioClient`、`ApiType`（`risbff` / `ciam` / `cnbff`）、`HttpMethod` 和明确 decoder，禁止 feature 自建 Dio 实例；鉴权 header 由拦截器注入，不得手拼。

## 7. 命名约定

- 页面：`{Feature}Page`（文件 `{feature}_page.dart`）；Controller：`{Feature}Controller`（`ChangeNotifier`）；状态对象：`{Feature}State`；Repository：`{Feature}Repository`。
- UIKit 公共组件使用 `MB` 前缀，文件名使用 `mb_` 前缀；文件与目录一律 snake_case。
- 私有成员 `_camelCase`；常量优先 `static const` 或顶层 `const`（小驼峰，非 SCREAMING_CAPS）。
- Pigeon 模型字段沿用 `f` 前缀（如 `LoginToken.fToken`）——仅限 Pigeon 契约，业务模型不用。
- 路由常量集中在 `AppRoutes`，路径以 `/` 开头小驼峰。

## 8. 构建与校验（强制门禁）

```bash
flutter analyze
flutter build ios --release --no-codesign
```

- 两项均为代码改动完成前的必执行门禁。
- Pigeon、ARB 或资源变更需先完成对应生成步骤，再执行门禁。
