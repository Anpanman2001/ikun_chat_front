---
name: code-review
description: chatfront 代码审查技能。任意 Dart 文件发生改动，或提交、合并前使用。按致命/警告/建议三级，针对 Provider + ApiClient + 自研 UIKit 的项目约定审查改动。
---

# chatfront 代码审查

先阅读 `.github/instructions/project-rules.instructions.md`，使用 `grep` / IDE 引用查找检查调用方和影响范围。发现优先，按严重度列出文件与行号；无发现时明确说明残余风险。

> 如需产出完整的、按 12 个类别分级的正式审查报告（写入 `.tmp/`），改用
> [review-code.instructions.md](../../instructions/review-code.instructions.md) 定义的完整流程。
> 本技能用于日常改动的快速项目合规审查。

## 致命问题（阻断）

- `core` 或 `uikit` 反向依赖 `features`，或 feature 页面绕过 Controller/Repository 直接访问网络。
- 路由参数未经类型检查导致运行时崩溃，或 `AppRoutes` 未注册新页面。
- token、验证码、身份标识等敏感数据写入日志或明文输出。
- 异步、监听、视频、动画、订阅未释放导致明确崩溃或泄漏。
- 生成文件（`*.g.dart`、`*.freezed.dart`、`app_localizations*.dart`）被手工修改但源定义未同步。

## 警告问题（非阻断）

- 新增硬编码路由、颜色、字体、图片路径或用户可见文案。
- 异步后使用 `BuildContext` 未检查 `mounted`。
- `build` 中包含请求、存储、监听注册或埋点副作用。
- Controller 状态更新遗漏 `notifyListeners()`，或并发请求缺少防重入。
- Repository 吞掉异常且没有可诊断日志或明确失败语义。
- 新增资源未同步 ARB（zh/en key 一致）或 `pubspec.yaml`。

## 建议（可选）

- 复杂 Widget 拆为 feature 私有组件。
- 行为变更补充 Controller、Repository 或 Widget 测试；当前不作为阻断项。
- 复用 `uikit` 与 `core` 现有能力，减少重复 helper。

## 验证

必须检查并报告以下两个门禁的结果：

```bash
flutter analyze
flutter build apk --debug
```
