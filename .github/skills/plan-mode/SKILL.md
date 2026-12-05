---
name: plan-mode
description: chatfront 任务规划技能。在新增页面、接口或 UIKit 组件前使用，输出落点清晰、符合项目分层与约定的实施步骤。
---

# chatfront 任务规划

## 前置分析

1. 使用 `grep` / `glob` / IDE 查找定位入口、调用链和受影响符号。
2. 阅读 `.github/instructions/project-rules.instructions.md` 与 `.github/copilot-instructions.md`。
3. 区分业务 feature、`core`、`uikit` 改动。
4. 明确状态、错误、缓存、本地化和资源影响。

## 高频任务模板

### 新增页面

1. 在 `lib/features/{feature}/page` 创建 `{name}_page.dart`。
2. 需要状态时在 `controller` 创建 `ChangeNotifier` 与状态对象。
3. 在 `AppRoutes`（`lib/core/router/app_routes.dart`）注册常量，并在 `lib/main.dart` 的 `ChatApp._onGenerateRoute` 构造页面与 Provider。
4. 使用 `uikit` 主题 Token（`context.appColor` / `context.appTypography` / `context.appShape`）和 ARB 文案。
5. 检查页面生命周期、监听释放与返回栈。

### 新增 API

1. 在 feature `service/` 的 Repository 中封装请求。
2. 在 `model/` 定义严格类型模型和 decoder。
3. 复用 `ApiClient` 与 `ApiResult<T>`，处理错误及缓存降级。
4. Controller 编排请求并发布 loading/data/error 状态。
5. 页面只消费 Controller 状态，不直接访问网络层。

### 新增 UIKit 组件

1. 抽象配置和 style-providing 协议，避免业务特化参数。
2. 从主题获取颜色、字体、形状（禁止硬编码），通过 `AppThemeScope` 注入。
3. 支持明暗主题及禁用、加载、点击等必要状态。
4. 在业务 feature 中接入，不让 `uikit` 反向依赖 feature。

## 计划输出

计划必须列出具体文件、依赖方向、实施顺序、风险和验证命令。验证固定包含：

```bash
flutter analyze
flutter build apk --debug
```

测试当前为建议项，不是阻断门禁。
